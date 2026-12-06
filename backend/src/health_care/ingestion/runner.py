"""P1 ingestion runner: collect, validate, upsert, publish, notify."""

from __future__ import annotations

import json
import os
from datetime import date
from pathlib import Path

from sqlalchemy import select
from sqlalchemy.orm import Session

from health_care.domain import campaign_window_status
from health_care.ingestion.rules import (
    NormalizedCampaign,
    NormalizedUnit,
    normalize_osm_feature,
    normalize_sesa_campaign,
)
from health_care.models import (
    Campaign,
    DataIssue,
    HealthUnit,
    IngestionRun,
    IssueOrigin,
    IssueStatus,
    Notification,
    Role,
    RunStatus,
    UnitSource,
    User,
    utcnow,
)

FIXTURES = Path(__file__).resolve().parents[1] / "fixtures"


def load_osm() -> dict:
    return json.loads((FIXTURES / "osm_units.geojson").read_text(encoding="utf-8"))


def load_sesa() -> dict:
    return json.loads((FIXTURES / "sesa_campaigns.json").read_text(encoding="utf-8"))


def _ingestion_issue(session: Session, description: str) -> bool:
    """Create a curation item once; repeated syncs must not duplicate it."""
    existing = session.scalar(
        select(DataIssue).where(
            DataIssue.origin == IssueOrigin.INGESTION.value,
            DataIssue.status == IssueStatus.OPEN.value,
            DataIssue.description == description,
        )
    )
    if existing is not None:
        return False
    session.add(
        DataIssue(
            origin=IssueOrigin.INGESTION.value,
            description=description,
            status=IssueStatus.OPEN.value,
        )
    )
    return True


def _upsert_unit(session: Session, unit: NormalizedUnit) -> None:
    existing = session.scalar(
        select(HealthUnit).where(HealthUnit.external_id == unit.external_id)
    )
    if existing is None:
        session.add(
            HealthUnit(
                external_id=unit.external_id,
                name=unit.name,
                type=unit.type,
                address=unit.address,
                neighborhood=unit.neighborhood,
                city=unit.city,
                latitude=unit.latitude,
                longitude=unit.longitude,
                services=unit.services,
                opening_hours=unit.opening_hours,
                published=True,
                source=UnitSource.OSM.value,
            )
        )
        return
    existing.name = unit.name
    existing.type = unit.type
    existing.address = unit.address
    existing.neighborhood = unit.neighborhood
    existing.city = unit.city
    existing.latitude = unit.latitude
    existing.longitude = unit.longitude
    existing.services = unit.services
    existing.opening_hours = unit.opening_hours
    existing.last_sync_at = utcnow()


def _upsert_campaign(
    session: Session, campaign: NormalizedCampaign, unit: HealthUnit | None
) -> None:
    existing = session.scalar(
        select(Campaign).where(Campaign.external_id == campaign.external_id)
    )
    if existing is None:
        session.add(
            Campaign(
                external_id=campaign.external_id,
                name=campaign.name,
                vaccine=campaign.vaccine,
                target_group=campaign.target_group,
                starts_on=campaign.starts_on,
                ends_on=campaign.ends_on,
                unit_id=unit.id if unit else None,
                source=UnitSource.SESA.value,
            )
        )
        return
    existing.name = campaign.name
    existing.vaccine = campaign.vaccine
    existing.target_group = campaign.target_group
    existing.starts_on = campaign.starts_on
    existing.ends_on = campaign.ends_on
    existing.unit_id = unit.id if unit else existing.unit_id


def _notify_active_campaigns(session: Session, run: IngestionRun, today: date) -> None:
    citizens = session.scalars(select(User).where(User.role == Role.CITIZEN.value)).all()
    if not citizens:
        return
    campaigns = session.scalars(select(Campaign)).all()
    existing = session.scalars(select(Notification).where(Notification.kind == "campaign")).all()
    seen = {(item.user_id, (item.payload or {}).get("campaign_id")) for item in existing}
    for campaign in campaigns:
        if campaign_window_status(campaign.starts_on, campaign.ends_on, today) != "active":
            continue
        for citizen in citizens:
            key = (citizen.id, campaign.id)
            if key in seen:
                continue
            session.add(
                Notification(
                    user_id=citizen.id,
                    kind="campaign",
                    title=f"Nova campanha: {campaign.name}",
                    body=(
                        f"Vacina: {campaign.vaccine}. Público-alvo: {campaign.target_group or 'livre'}."
                        " Consulte a unidade de saúde mais próxima no mapa."
                    ),
                    payload={"campaign_id": campaign.id},
                )
            )
            seen.add(key)
            run.notifications_created += 1


def run_ingestion(session: Session, triggered_by_id: int | None = None) -> IngestionRun:
    """Execute one publication cycle (P1) and persist its audit trail."""

    failed_sources = {
        item.strip().lower()
        for item in os.environ.get("SIMULATE_SOURCE_FAILURE", "").split(",")
        if item.strip()
    }
    today = date.today()
    run = IngestionRun(
        source="sesa+osm",
        status=RunStatus.SUCCESS.value,
        triggered_by_id=triggered_by_id,
    )
    session.add(run)
    session.flush()

    source_errors: list[str] = []

    if {"osm", "openstreetmap"} & failed_sources:
        source_errors.append("OpenStreetMap indisponível (falha simulada)")
    else:
        payload = load_osm()
        for feature in payload.get("features", []):
            unit, problems = normalize_osm_feature(feature)
            if unit is None or problems:
                label = feature.get("id") or "sem id"
                if _ingestion_issue(
                    session, f"OSM {label}: " + "; ".join(problems or ["registro inválido"])
                ):
                    run.issues_created += 1
                continue
            _upsert_unit(session, unit)
            run.units_upserted += 1
        # Make freshly inserted units visible to the SESA campaign references
        # (the session runs with autoflush disabled).
        session.flush()

    if "sesa" in failed_sources:
        source_errors.append("SESA-ES indisponível (falha simulada)")
    else:
        payload = load_sesa()
        for raw in payload.get("campaigns", []):
            campaign, problems = normalize_sesa_campaign(raw)
            if campaign is None or problems:
                label = raw.get("external_id") or "sem id"
                if _ingestion_issue(
                    session,
                    f"SESA-ES {label}: " + "; ".join(problems or ["registro inválido"]),
                ):
                    run.issues_created += 1
                continue
            unit = None
            if campaign.unit_external_id:
                unit = session.scalar(
                    select(HealthUnit).where(
                        HealthUnit.external_id == campaign.unit_external_id
                    )
                )
                if unit is None:
                    if _ingestion_issue(
                        session,
                        f"SESA-ES {campaign.external_id}: unidade referenciada "
                        f"{campaign.unit_external_id!r} não encontrada",
                    ):
                        run.issues_created += 1
            _upsert_campaign(session, campaign, unit)
            run.campaigns_upserted += 1

    _notify_active_campaigns(session, run, today)

    run.finished_at = utcnow()
    if source_errors:
        run.status = RunStatus.FAILED.value
        run.error = "; ".join(source_errors)
    session.flush()
    return run
