"""Pure business rules for vaccination status and appointment transitions.

Kept free of database imports so the rules are unit-testable in isolation and
map directly to the BPMN gateways of P2 ("Dose atrasada?", "Solicitação
válida?", "Há vaga?").
"""

from __future__ import annotations

from datetime import date, datetime

from health_care.models import AppointmentStatus, DoseStatus


def dose_status(
    *,
    applied_on: date | None,
    expected_on: date | None,
    has_open_appointment: bool,
    today: date,
) -> str:
    if applied_on is not None:
        return DoseStatus.APPLIED.value
    if has_open_appointment:
        return DoseStatus.SCHEDULED.value
    if expected_on is not None and expected_on < today:
        return DoseStatus.OVERDUE.value
    return DoseStatus.DUE.value


def days_overdue(expected_on: date | None, today: date) -> int:
    if expected_on is None or expected_on >= today:
        return 0
    return (today - expected_on).days


def campaign_window_status(starts_on: date, ends_on: date, today: date) -> str:
    if today < starts_on:
        return "scheduled"
    if today > ends_on:
        return "ended"
    return "active"


_TRANSITIONS: dict[str, set[str]] = {
    AppointmentStatus.REQUESTED.value: {
        AppointmentStatus.CONFIRMED.value,
        AppointmentStatus.REFUSED.value,
    },
    AppointmentStatus.CONFIRMED.value: set(),
    AppointmentStatus.REFUSED.value: set(),
}


class AppointmentTransitionError(ValueError):
    pass


def transition_appointment(current: str, target: str) -> str:
    allowed = _TRANSITIONS.get(current, set())
    if target not in allowed:
        raise AppointmentTransitionError(
            f"transição inválida: {current!r} -> {target!r}"
        )
    return target


def appointment_is_open(status: str) -> bool:
    return status in {AppointmentStatus.REQUESTED.value, AppointmentStatus.CONFIRMED.value}


def appointment_is_pending(status: str) -> bool:
    return status == AppointmentStatus.REQUESTED.value


def confirm_scheduled_at(value: datetime, now: datetime) -> datetime:
    if value <= now:
        raise ValueError("a data de agendamento deve estar no futuro")
    return value
