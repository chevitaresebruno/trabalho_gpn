from datetime import datetime, timezone
from zoneinfo import ZoneInfo

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import select
from sqlalchemy.orm import Session

from health_care.db import get_session
from health_care.deps import require_roles
from health_care.domain import transition_appointment, confirm_scheduled_at
from health_care.models import (
    AppointmentRequest,
    AppointmentStatus,
    Notification,
    Role,
    User,
)
from health_care.presenters import appointment_dict
from health_care.schemas import ConfirmIn, RefuseIn

router = APIRouter(prefix="/ubs", tags=["unidade de saúde"])

ubs_only = require_roles(Role.UBS.value)

# O formulário do app envia data/hora local sem fuso; assumimos o fuso da região.
LOCAL_TZ = ZoneInfo("America/Sao_Paulo")


def _request_for_unit(session: Session, request_id: int, user: User) -> AppointmentRequest:
    request = session.get(AppointmentRequest, request_id)
    if request is None:
        raise HTTPException(status_code=404, detail="Solicitação não encontrada")
    if user.ubs_id is None or request.unit_id != user.ubs_id:
        raise HTTPException(status_code=403, detail="Solicitação pertence a outra unidade")
    return request


@router.get("/requests")
def list_requests(
    status_filter: str | None = Query(default=None, alias="status"),
    user: User = Depends(ubs_only),
    session: Session = Depends(get_session),
) -> list[dict]:
    if user.ubs_id is None:
        raise HTTPException(status_code=403, detail="Perfil sem unidade vinculada")
    stmt = (
        select(AppointmentRequest)
        .where(AppointmentRequest.unit_id == user.ubs_id)
        .order_by(AppointmentRequest.requested_at.asc())
    )
    if status_filter:
        stmt = stmt.where(AppointmentRequest.status == status_filter)
    return [appointment_dict(item) for item in session.scalars(stmt).all()]


@router.post("/requests/{request_id}/confirm")
def confirm_request(
    request_id: int,
    payload: ConfirmIn,
    user: User = Depends(ubs_only),
    session: Session = Depends(get_session),
) -> dict:
    request = _request_for_unit(session, request_id, user)
    try:
        transition_appointment(request.status, AppointmentStatus.CONFIRMED.value)
    except ValueError as exc:
        raise HTTPException(status_code=409, detail=str(exc)) from exc

    scheduled_local = payload.scheduled_at
    if scheduled_local.tzinfo is None:
        scheduled_local = scheduled_local.replace(tzinfo=LOCAL_TZ)
    try:
        confirm_scheduled_at(scheduled_local, datetime.now(LOCAL_TZ))
    except ValueError as exc:
        raise HTTPException(status_code=422, detail=str(exc)) from exc

    request.status = AppointmentStatus.CONFIRMED.value
    request.scheduled_at = scheduled_local.astimezone(timezone.utc)
    request.responded_by_id = user.id
    request.responded_at = datetime.now(timezone.utc)
    session.add(
        Notification(
            user_id=request.citizen_id,
            kind="appointment_confirmed",
            title="Agendamento confirmado",
            body=(
                f"{request.record.vaccine} ({request.record.dose_label}) confirmada para "
                f"{scheduled_local.strftime('%d/%m/%Y %H:%M')} em {request.unit.name}."
            ),
            payload={"request_id": request.id, "unit_id": request.unit_id},
        )
    )
    session.commit()
    session.refresh(request)
    return appointment_dict(request)


@router.post("/requests/{request_id}/refuse")
def refuse_request(
    request_id: int,
    payload: RefuseIn,
    user: User = Depends(ubs_only),
    session: Session = Depends(get_session),
) -> dict:
    request = _request_for_unit(session, request_id, user)
    try:
        transition_appointment(request.status, AppointmentStatus.REFUSED.value)
    except ValueError as exc:
        raise HTTPException(status_code=409, detail=str(exc)) from exc
    request.status = AppointmentStatus.REFUSED.value
    request.refusal_reason = payload.reason
    request.responded_by_id = user.id
    request.responded_at = datetime.now(timezone.utc)
    session.add(
        Notification(
            user_id=request.citizen_id,
            kind="appointment_refused",
            title="Solicitação sem vaga",
            body=(
                f"A UBS não conseguiu confirmar {request.record.vaccine} agora: "
                f"{payload.reason}"
            ),
            payload={"request_id": request.id},
        )
    )
    session.commit()
    session.refresh(request)
    return appointment_dict(request)
