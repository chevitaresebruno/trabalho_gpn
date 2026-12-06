"""Idempotent demo seed: ingestion, demo users, vaccination records."""

from __future__ import annotations

from datetime import date, timedelta

from sqlalchemy import func, select
from sqlalchemy.orm import Session

from health_care.domain import campaign_window_status
from health_care.ingestion.runner import run_ingestion
from health_care.models import (
    Campaign,
    HealthUnit,
    Notification,
    Role,
    User,
    VaccinationRecord,
)
from health_care.security import hash_password

DEMO_PASSWORD = "demo1234"


def seed(session: Session) -> dict:
    existing_users = session.scalar(select(func.count()).select_from(User)) or 0
    if existing_users:
        return {"skipped": True, "reason": "banco já possui usuários"}

    # P1 pipeline first: units and campaigns come from the official fixtures.
    run = run_ingestion(session)
    session.flush()

    unit = session.scalar(
        select(HealthUnit).where(HealthUnit.external_id == "osm:ubs-jardim-camburi")
    )

    citizen = User(
        email="cidadao@demo.com",
        name="Lucas Martins",
        password_hash=hash_password(DEMO_PASSWORD),
        role=Role.CITIZEN.value,
        birth_date=date(1994, 3, 18),
    )
    staff = User(
        email="staff@demo.com",
        name="Ana Souza (Curadoria)",
        password_hash=hash_password(DEMO_PASSWORD),
        role=Role.STAFF.value,
    )
    ubs_user = User(
        email="ubs@demo.com",
        name="Enf. Carla Dias — UBS Jardim Camburi",
        password_hash=hash_password(DEMO_PASSWORD),
        role=Role.UBS.value,
        ubs_id=unit.id if unit else None,
    )
    session.add_all([citizen, staff, ubs_user])
    session.flush()

    today = date.today()
    records = [
        VaccinationRecord(
            citizen_id=citizen.id,
            vaccine="Tríplice viral",
            dose_label="1ª dose",
            applied_on=today - timedelta(days=420),
            notes="Aplicada na UBS Jardim Camburi",
        ),
        VaccinationRecord(
            citizen_id=citizen.id,
            vaccine="Influenza",
            dose_label="Dose anual 2026",
            expected_on=today - timedelta(days=35),
            notes="Campanha anual — dose em atraso",
        ),
        VaccinationRecord(
            citizen_id=citizen.id,
            vaccine="COVID-19 (reforço)",
            dose_label="Reforço anual",
            expected_on=today + timedelta(days=30),
        ),
        VaccinationRecord(
            citizen_id=citizen.id,
            vaccine="Hepatite B",
            dose_label="Esquema completo",
            applied_on=today - timedelta(days=800),
        ),
    ]
    session.add_all(records)

    # Notifications for active campaigns (same dedupe contract as ingestion).
    campaigns = session.scalars(select(Campaign)).all()
    for campaign in campaigns:
        if campaign_window_status(campaign.starts_on, campaign.ends_on, today) != "active":
            continue
        session.add(
            Notification(
                user_id=citizen.id,
                kind="campaign",
                title=f"Nova campanha: {campaign.name}",
                body=(
                    f"Vacina: {campaign.vaccine}. Público-alvo: "
                    f"{campaign.target_group or 'livre'}."
                ),
                payload={"campaign_id": campaign.id},
            )
        )

    session.commit()
    return {
        "seeded": True,
        "ingestion_run": run.id,
        "users": ["cidadao@demo.com", "staff@demo.com", "ubs@demo.com"],
        "password": DEMO_PASSWORD,
    }
