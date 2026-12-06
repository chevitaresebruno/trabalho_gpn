"""JSON presenters shared by the API routers."""

from __future__ import annotations

from datetime import date

from health_care.domain import (
    appointment_is_open,
    campaign_window_status,
    days_overdue,
    dose_status,
)
from health_care.models import (
    AppointmentRequest,
    Campaign,
    DataIssue,
    HealthUnit,
    IngestionRun,
    Notification,
    User,
    VaccinationRecord,
)


def user_dict(user: User) -> dict:
    return {
        "id": user.id,
        "name": user.name,
        "email": user.email,
        "role": user.role,
        "birth_date": user.birth_date.isoformat() if user.birth_date else None,
        "ubs_id": user.ubs_id,
        "ubs_name": user.ubs.name if user.ubs else None,
    }


def unit_dict(unit: HealthUnit) -> dict:
    return {
        "id": unit.id,
        "name": unit.name,
        "type": unit.type,
        "address": unit.address,
        "neighborhood": unit.neighborhood,
        "city": unit.city,
        "latitude": unit.latitude,
        "longitude": unit.longitude,
        "services": unit.services or [],
        "opening_hours": unit.opening_hours,
        "published": unit.published,
        "source": unit.source,
        "last_sync_at": unit.last_sync_at.isoformat() if unit.last_sync_at else None,
    }


def campaign_dict(campaign: Campaign, today: date) -> dict:
    return {
        "id": campaign.id,
        "name": campaign.name,
        "vaccine": campaign.vaccine,
        "target_group": campaign.target_group,
        "starts_on": campaign.starts_on.isoformat(),
        "ends_on": campaign.ends_on.isoformat(),
        "status": campaign_window_status(campaign.starts_on, campaign.ends_on, today),
        "unit_id": campaign.unit_id,
        "unit_name": campaign.unit.name if campaign.unit else None,
        "source": campaign.source,
    }


def record_dict(
    record: VaccinationRecord, appointments: list[AppointmentRequest], today: date
) -> dict:
    confirmed = next(
        (
            appointment
            for appointment in appointments
            if appointment.record_id == record.id
            and appointment.status == "confirmed"
            and appointment_is_open(appointment.status)
        ),
        None,
    )
    pending = next(
        (
            appointment
            for appointment in appointments
            if appointment.record_id == record.id and appointment.status == "requested"
        ),
        None,
    )
    status = dose_status(
        applied_on=record.applied_on,
        expected_on=record.expected_on,
        has_open_appointment=confirmed is not None,
        today=today,
    )
    return {
        "id": record.id,
        "vaccine": record.vaccine,
        "dose_label": record.dose_label,
        "expected_on": record.expected_on.isoformat() if record.expected_on else None,
        "applied_on": record.applied_on.isoformat() if record.applied_on else None,
        "notes": record.notes,
        "status": status,
        "days_overdue": days_overdue(record.expected_on, today)
        if status == "overdue"
        else 0,
        "scheduled_at": confirmed.scheduled_at.isoformat() if confirmed and confirmed.scheduled_at else None,
        "unit_name": confirmed.unit.name if confirmed and confirmed.unit else None,
        "pending_request": pending is not None,
        "pending_since": pending.requested_at.isoformat() if pending else None,
    }


def appointment_dict(appointment: AppointmentRequest) -> dict:
    return {
        "id": appointment.id,
        "status": appointment.status,
        "requested_at": appointment.requested_at.isoformat(),
        "scheduled_at": appointment.scheduled_at.isoformat() if appointment.scheduled_at else None,
        "refusal_reason": appointment.refusal_reason,
        "unit_id": appointment.unit_id,
        "unit_name": appointment.unit.name if appointment.unit else None,
        "unit_address": appointment.unit.address if appointment.unit else None,
        "record_id": appointment.record_id,
        "vaccine": appointment.record.vaccine if appointment.record else None,
        "dose_label": appointment.record.dose_label if appointment.record else None,
        "citizen_name": appointment.citizen.name if hasattr(appointment, "citizen") and appointment.citizen else None,
    }


def notification_dict(notification: Notification) -> dict:
    return {
        "id": notification.id,
        "kind": notification.kind,
        "title": notification.title,
        "body": notification.body,
        "payload": notification.payload or {},
        "read": notification.read_at is not None,
        "created_at": notification.created_at.isoformat(),
    }


def issue_dict(issue: DataIssue) -> dict:
    return {
        "id": issue.id,
        "origin": issue.origin,
        "description": issue.description,
        "status": issue.status,
        "resolution_note": issue.resolution_note,
        "created_at": issue.created_at.isoformat(),
        "resolved_at": issue.resolved_at.isoformat() if issue.resolved_at else None,
        "unit_id": issue.unit_id,
        "unit_name": issue.unit.name if issue.unit else None,
        "campaign_id": issue.campaign_id,
        "campaign_name": issue.campaign.name if issue.campaign else None,
        "citizen_name": issue.citizen.name if issue.citizen else ("Ingestão automática" if issue.origin == "ingestion" else None),
    }


def run_dict(run: IngestionRun) -> dict:
    return {
        "id": run.id,
        "source": run.source,
        "status": run.status,
        "started_at": run.started_at.isoformat(),
        "finished_at": run.finished_at.isoformat() if run.finished_at else None,
        "units_upserted": run.units_upserted,
        "campaigns_upserted": run.campaigns_upserted,
        "issues_created": run.issues_created,
        "notifications_created": run.notifications_created,
        "error": run.error,
    }
