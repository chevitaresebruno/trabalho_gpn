"""Unit tests for pure business rules (no database needed)."""

from __future__ import annotations

from datetime import date, datetime, timedelta

import pytest

from health_care.domain import (
    AppointmentTransitionError,
    campaign_window_status,
    confirm_scheduled_at,
    days_overdue,
    dose_status,
    transition_appointment,
)

TODAY = date(2026, 12, 6)


class TestDoseStatus:
    def test_applied_wins_over_everything(self) -> None:
        assert (
            dose_status(
                applied_on=TODAY - timedelta(days=10),
                expected_on=TODAY - timedelta(days=100),
                has_open_appointment=True,
                today=TODAY,
            )
            == "applied"
        )

    def test_confirmed_appointment_marks_scheduled(self) -> None:
        assert (
            dose_status(
                applied_on=None,
                expected_on=TODAY - timedelta(days=100),
                has_open_appointment=True,
                today=TODAY,
            )
            == "scheduled"
        )

    def test_past_expected_date_is_overdue(self) -> None:
        assert (
            dose_status(
                applied_on=None,
                expected_on=TODAY - timedelta(days=1),
                has_open_appointment=False,
                today=TODAY,
            )
            == "overdue"
        )

    def test_future_expected_date_is_due(self) -> None:
        assert (
            dose_status(
                applied_on=None,
                expected_on=TODAY + timedelta(days=1),
                has_open_appointment=False,
                today=TODAY,
            )
            == "due"
        )

    def test_no_expected_date_is_due(self) -> None:
        assert (
            dose_status(
                applied_on=None,
                expected_on=None,
                has_open_appointment=False,
                today=TODAY,
            )
            == "due"
        )


class TestDaysOverdue:
    def test_counts_only_past_dates(self) -> None:
        assert days_overdue(TODAY - timedelta(days=35), TODAY) == 35
        assert days_overdue(TODAY, TODAY) == 0
        assert days_overdue(TODAY + timedelta(days=5), TODAY) == 0
        assert days_overdue(None, TODAY) == 0


class TestCampaignWindow:
    def test_window_boundaries(self) -> None:
        assert campaign_window_status(TODAY + timedelta(days=1), TODAY + timedelta(days=5), TODAY) == "scheduled"
        assert campaign_window_status(TODAY - timedelta(days=5), TODAY + timedelta(days=5), TODAY) == "active"
        assert campaign_window_status(TODAY - timedelta(days=5), TODAY - timedelta(days=1), TODAY) == "ended"


class TestAppointmentTransitions:
    def test_requested_can_be_confirmed_or_refused(self) -> None:
        assert transition_appointment("requested", "confirmed") == "confirmed"
        assert transition_appointment("requested", "refused") == "refused"

    def test_terminal_states_are_final(self) -> None:
        with pytest.raises(AppointmentTransitionError):
            transition_appointment("confirmed", "refused")
        with pytest.raises(AppointmentTransitionError):
            transition_appointment("refused", "confirmed")

    def test_confirm_requires_future_datetime(self) -> None:
        now = datetime(2026, 12, 6, 10, 0)
        assert confirm_scheduled_at(now + timedelta(days=1), now) == now + timedelta(days=1)
        with pytest.raises(ValueError):
            confirm_scheduled_at(now - timedelta(minutes=1), now)
