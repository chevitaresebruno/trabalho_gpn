from datetime import date

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.orm import Session

from health_care.db import get_session
from health_care.deps import require_roles
from health_care.models import (
    AppointmentRequest,
    Campaign,
    DataIssue,
    HealthUnit,
    IssueOrigin,
    IssueStatus,
    Notification,
    Role,
    User,
    VaccinationRecord,
)
from health_care.presenters import (
    appointment_dict,
    issue_dict,
    record_dict,
)
from health_care.schemas import AppointmentCreateIn, DataIssueIn

router = APIRouter(prefix="/me", tags=["cidadão"])

citizen_only = require_roles(Role.CITIZEN.value)

OPEN_STATUSES = ("requested", "confirmed")


@router.get("/records")
def my_records(
    user: User = Depends(citizen_only), session: Session = Depends(get_session)
) -> list[dict]:
    today = date.today()
    records = session.scalars(
        select(VaccinationRecord).where(VaccinationRecord.citizen_id == user.id)
    ).all()
    appointments = session.scalars(
        select(AppointmentRequest).where(AppointmentRequest.citizen_id == user.id)
    ).all()
    return [record_dict(record, list(appointments), today) for record in records]


@router.post("/appointments")
def request_appointment(
    payload: AppointmentCreateIn,
    user: User = Depends(citizen_only),
    session: Session = Depends(get_session),
) -> dict:
    record = session.get(VaccinationRecord, payload.record_id)
    if record is None or record.citizen_id != user.id:
        raise HTTPException(status_code=404, detail="Registro vacinal não encontrado")
    if record.applied_on is not None:
        raise HTTPException(status_code=409, detail="Esta dose já foi aplicada")
    open_request = session.scalar(
        select(AppointmentRequest).where(
            AppointmentRequest.record_id == record.id,
            AppointmentRequest.status.in_(OPEN_STATUSES),
        )
    )
    if open_request is not None:
        raise HTTPException(
            status_code=409, detail="Já existe uma solicitação em aberto para esta dose"
        )
    unit = session.get(HealthUnit, payload.unit_id)
    if unit is None or not unit.published:
        raise HTTPException(status_code=404, detail="Unidade de saúde não encontrada")

    request = AppointmentRequest(
        citizen_id=user.id, record_id=record.id, unit_id=unit.id
    )
    session.add(request)
    session.flush()

    for ubs_user in session.scalars(
        select(User).where(User.role == Role.UBS.value, User.ubs_id == unit.id)
    ):
        session.add(
            Notification(
                user_id=ubs_user.id,
                kind="appointment_request",
                title="Nova solicitação de agendamento",
                body=f"{user.name} solicitou {record.vaccine} ({record.dose_label}).",
                payload={"request_id": request.id},
            )
        )
    session.commit()
    session.refresh(request)
    return appointment_dict(request)


@router.get("/appointments")
def my_appointments(
    user: User = Depends(citizen_only), session: Session = Depends(get_session)
) -> list[dict]:
    appointments = session.scalars(
        select(AppointmentRequest)
        .where(AppointmentRequest.citizen_id == user.id)
        .order_by(AppointmentRequest.requested_at.desc())
    ).all()
    return [appointment_dict(item) for item in appointments]


@router.post("/issues")
def report_issue(
    payload: DataIssueIn,
    user: User = Depends(citizen_only),
    session: Session = Depends(get_session),
) -> dict:
    if payload.unit_id is None and payload.campaign_id is None:
        raise HTTPException(
            status_code=422, detail="Informe a unidade ou a campanha com problema"
        )
    if payload.unit_id is not None and session.get(HealthUnit, payload.unit_id) is None:
        raise HTTPException(status_code=404, detail="Unidade de saúde não encontrada")
    if payload.campaign_id is not None and session.get(Campaign, payload.campaign_id) is None:
        raise HTTPException(status_code=404, detail="Campanha não encontrada")

    issue = DataIssue(
        origin=IssueOrigin.CITIZEN.value,
        citizen_id=user.id,
        unit_id=payload.unit_id,
        campaign_id=payload.campaign_id,
        description=payload.description,
        status=IssueStatus.OPEN.value,
    )
    session.add(issue)
    session.flush()
    for staff in session.scalars(select(User).where(User.role == Role.STAFF.value)):
        session.add(
            Notification(
                user_id=staff.id,
                kind="data_issue",
                title="Novo reporte de inconsistência",
                body=payload.description[:160],
                payload={"issue_id": issue.id},
            )
        )
    session.commit()
    session.refresh(issue)
    return issue_dict(issue)


@router.get("/issues")
def my_issues(
    user: User = Depends(citizen_only), session: Session = Depends(get_session)
) -> list[dict]:
    issues = session.scalars(
        select(DataIssue)
        .where(DataIssue.citizen_id == user.id)
        .order_by(DataIssue.created_at.desc())
    ).all()
    return [issue_dict(item) for item in issues]
