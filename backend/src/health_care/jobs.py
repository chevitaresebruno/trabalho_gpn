"""Scheduled jobs for P2: daily overdue-dose detection and re-evaluation."""

from __future__ import annotations

from datetime import date

from sqlalchemy import select
from sqlalchemy.orm import Session

from health_care.db import SessionLocal
from health_care.domain import dose_status
from health_care.models import (
    AppointmentRequest,
    Notification,
    Role,
    User,
)


def run_daily_route(session: Session | None = None) -> dict:
    """Detect overdue doses and create one notification per citizen/record.

    Runs like the "Rota diária de verificação" start event of P2; the 7-day
    re-evaluation of the BPMN timer is represented by this daily cadence plus
    the notification dedupe below.
    """

    owns_session = session is None
    if session is None:
        session = SessionLocal()
    try:
        today = date.today()
        created = 0
        citizens = session.scalars(select(User).where(User.role == Role.CITIZEN.value)).all()
        for citizen in citizens:
            appointments = session.scalars(
                select(AppointmentRequest).where(
                    AppointmentRequest.citizen_id == citizen.id
                )
            ).all()
            confirmed_records = {
                appointment.record_id
                for appointment in appointments
                if appointment.status == "confirmed"
            }
            previous = session.scalars(
                select(Notification).where(
                    Notification.user_id == citizen.id,
                    Notification.kind == "dose_overdue",
                )
            ).all()
            seen_records = {(item.payload or {}).get("record_id") for item in previous}
            for record in citizen.records:
                status = dose_status(
                    applied_on=record.applied_on,
                    expected_on=record.expected_on,
                    has_open_appointment=record.id in confirmed_records,
                    today=today,
                )
                if status != "overdue" or record.id in seen_records:
                    continue
                session.add(
                    Notification(
                        user_id=citizen.id,
                        kind="dose_overdue",
                        title=f"Dose de {record.vaccine} em atraso",
                        body=(
                            f"A {record.dose_label} estava prevista para "
                            f"{record.expected_on.strftime('%d/%m/%Y') if record.expected_on else 'data anterior'}."
                            " Toque para solicitar um agendamento."
                        ),
                        payload={
                            "record_id": record.id,
                            "expected_on": record.expected_on.isoformat()
                            if record.expected_on
                            else None,
                        },
                    )
                )
                created += 1
        if owns_session:
            session.commit()
        else:
            session.flush()
        return {"notifications_created": created, "date": today.isoformat()}
    finally:
        if owns_session:
            session.close()
