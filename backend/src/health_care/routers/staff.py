from datetime import date, datetime, timezone

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from health_care.db import get_session
from health_care.deps import require_roles
from health_care.ingestion.runner import run_ingestion
from health_care.jobs import run_daily_route
from health_care.models import (
    AppointmentRequest,
    Campaign,
    DataIssue,
    HealthUnit,
    IngestionRun,
    IssueStatus,
    Notification,
    Role,
    User,
    VaccinationRecord,
)
from health_care.presenters import issue_dict, run_dict, unit_dict
from health_care.schemas import ResolveIssueIn, UnitPublishIn

router = APIRouter(prefix="/staff", tags=["equipe de dados e curadoria"])

staff_only = require_roles(Role.STAFF.value)


@router.get("/overview")
def overview(
    _: User = Depends(staff_only), session: Session = Depends(get_session)
) -> dict:
    today = date.today()
    units = session.scalar(select(func.count()).select_from(HealthUnit)) or 0
    published = (
        session.scalar(
            select(func.count()).select_from(HealthUnit).where(HealthUnit.published.is_(True))
        )
        or 0
    )
    open_issues = (
        session.scalar(
            select(func.count())
            .select_from(DataIssue)
            .where(DataIssue.status == IssueStatus.OPEN.value)
        )
        or 0
    )
    pending_requests = (
        session.scalar(
            select(func.count())
            .select_from(AppointmentRequest)
            .where(AppointmentRequest.status == "requested")
        )
        or 0
    )
    active_campaigns = (
        session.scalar(
            select(func.count())
            .select_from(Campaign)
            .where(Campaign.starts_on <= today, Campaign.ends_on >= today)
        )
        or 0
    )
    citizens = (
        session.scalar(
            select(func.count()).select_from(User).where(User.role == Role.CITIZEN.value)
        )
        or 0
    )
    records = session.scalars(select(VaccinationRecord)).all()
    overdue = sum(
        1
        for record in records
        if record.applied_on is None and record.expected_on and record.expected_on < today
    )
    last_run = session.scalar(
        select(IngestionRun).order_by(IngestionRun.started_at.desc()).limit(1)
    )
    return {
        "units": units,
        "published_units": published,
        "open_issues": open_issues,
        "pending_requests": pending_requests,
        "active_campaigns": active_campaigns,
        "citizens": citizens,
        "overdue_records": overdue,
        "last_run": run_dict(last_run) if last_run else None,
    }


@router.post("/sync")
def trigger_sync(
    user: User = Depends(staff_only), session: Session = Depends(get_session)
) -> dict:
    run = run_ingestion(session, triggered_by_id=user.id)
    session.commit()
    session.refresh(run)
    return run_dict(run)


@router.get("/ingestion-runs")
def ingestion_runs(
    _: User = Depends(staff_only), session: Session = Depends(get_session)
) -> list[dict]:
    runs = session.scalars(
        select(IngestionRun).order_by(IngestionRun.started_at.desc()).limit(20)
    ).all()
    return [run_dict(run) for run in runs]


@router.get("/issues")
def list_issues(
    status_filter: str | None = Query(default=None, alias="status"),
    _: User = Depends(staff_only),
    session: Session = Depends(get_session),
) -> list[dict]:
    stmt = select(DataIssue).order_by(DataIssue.created_at.desc())
    if status_filter:
        stmt = stmt.where(DataIssue.status == status_filter)
    return [issue_dict(issue) for issue in session.scalars(stmt).all()]


@router.post("/issues/{issue_id}/resolve")
def resolve_issue(
    issue_id: int,
    payload: ResolveIssueIn,
    user: User = Depends(staff_only),
    session: Session = Depends(get_session),
) -> dict:
    issue = session.get(DataIssue, issue_id)
    if issue is None:
        raise HTTPException(status_code=404, detail="Reporte não encontrado")
    if issue.status == IssueStatus.RESOLVED.value:
        raise HTTPException(status_code=409, detail="Reporte já resolvido")
    issue.status = IssueStatus.RESOLVED.value
    issue.resolution_note = payload.note
    issue.resolved_at = datetime.now(timezone.utc)
    if issue.citizen_id is not None:
        session.add(
            Notification(
                user_id=issue.citizen_id,
                kind="issue_resolved",
                title="Seu reporte foi tratado",
                body=f"Retorno da curadoria: {payload.note}",
                payload={"issue_id": issue.id},
            )
        )
    session.commit()
    return issue_dict(issue)


@router.get("/units")
def all_units(
    _: User = Depends(staff_only), session: Session = Depends(get_session)
) -> list[dict]:
    units = session.scalars(select(HealthUnit).order_by(HealthUnit.name)).all()
    return [unit_dict(unit) for unit in units]


@router.patch("/units/{unit_id}/publish")
def publish_unit(
    unit_id: int,
    payload: UnitPublishIn,
    _: User = Depends(staff_only),
    session: Session = Depends(get_session),
) -> dict:
    unit = session.get(HealthUnit, unit_id)
    if unit is None:
        raise HTTPException(status_code=404, detail="Unidade não encontrada")
    unit.published = payload.published
    session.commit()
    return unit_dict(unit)


@router.post("/run-daily-route")
def trigger_daily_route(
    _: User = Depends(staff_only), session: Session = Depends(get_session)
) -> dict:
    result = run_daily_route(session)
    session.commit()
    return result
