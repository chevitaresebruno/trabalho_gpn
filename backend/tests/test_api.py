"""End-to-end API tests: P1 publication cycle and P2 vaccination follow-up.

Requires a reachable Postgres (use `docker compose -f docker-compose.test.yml`).
Skipped automatically when the database is unavailable.
"""

from __future__ import annotations

import os
from datetime import datetime, timedelta

import pytest

os.environ.setdefault("DATABASE_URL", "postgresql+psycopg://gpn:gpn@localhost:5432/gpn")
os.environ.setdefault("JWT_SECRET", "test-secret-with-enough-length-123456")
os.environ.setdefault("SEED_DEMO", "false")

from sqlalchemy.exc import OperationalError  # noqa: E402

from health_care.db import Base, SessionLocal, engine  # noqa: E402

try:  # pragma: no cover - depends on local infrastructure
    with engine.connect():
        pass
except OperationalError:  # pragma: no cover
    pytest.skip("Postgres de teste indisponível", allow_module_level=True)

from fastapi.testclient import TestClient  # noqa: E402

from health_care.main import app  # noqa: E402
from health_care.seed import seed  # noqa: E402

pytestmark = pytest.mark.integration


@pytest.fixture(scope="module")
def client():
    Base.metadata.drop_all(engine)
    Base.metadata.create_all(engine)
    with SessionLocal() as session:
        seed(session)
    with TestClient(app) as test_client:
        yield test_client


def login(client: TestClient, email: str, password: str = "demo1234") -> dict:
    response = client.post("/api/auth/login", json={"email": email, "password": password})
    assert response.status_code == 200, response.text
    token = response.json()["access_token"]
    return {"Authorization": f"Bearer {token}"}


class TestAuth:
    def test_invalid_credentials_are_rejected(self, client: TestClient) -> None:
        response = client.post(
            "/api/auth/login", json={"email": "cidadao@demo.com", "password": "errada"}
        )
        assert response.status_code == 401

    def test_role_is_enforced(self, client: TestClient) -> None:
        headers = login(client, "cidadao@demo.com")
        response = client.get("/api/staff/overview", headers=headers)
        assert response.status_code == 403


class TestProcesses:
    def test_p1_publication_cycle(self, client: TestClient) -> None:
        headers = login(client, "staff@demo.com")
        overview = client.get("/api/staff/overview", headers=headers).json()
        assert overview["units"] >= 7
        assert overview["active_campaigns"] >= 2

        response = client.post("/api/staff/sync", headers=headers)
        assert response.status_code == 200, response.text
        run = response.json()
        assert run["status"] == "success"
        assert run["units_upserted"] >= 7
        assert run["campaigns_upserted"] >= 3

        issues = client.get("/api/staff/issues?status=open", headers=headers).json()
        assert any(issue["origin"] == "ingestion" for issue in issues)

        runs = client.get("/api/staff/ingestion-runs", headers=headers).json()
        assert runs and runs[0]["status"] == "success"

        # Repeated syncs must not duplicate curation items.
        client.post("/api/staff/sync", headers=headers)
        issues = client.get("/api/staff/issues?status=open", headers=headers).json()
        descriptions = [issue["description"] for issue in issues]
        assert len(descriptions) == len(set(descriptions))

    def test_p1_source_failure_is_audited(self, client: TestClient, monkeypatch) -> None:
        headers = login(client, "staff@demo.com")
        monkeypatch.setenv("SIMULATE_SOURCE_FAILURE", "sesa")
        response = client.post("/api/staff/sync", headers=headers)
        assert response.status_code == 200
        run = response.json()
        assert run["status"] == "failed"
        assert "SESA-ES" in (run["error"] or "")
        assert run["campaigns_upserted"] == 0

    def test_p2_vaccination_follow_up(self, client: TestClient) -> None:
        citizen = login(client, "cidadao@demo.com")
        records = client.get("/api/me/records", headers=citizen).json()
        overdue = next(record for record in records if record["status"] == "overdue")
        assert overdue["days_overdue"] > 0

        # Daily route creates the overdue notification once.
        staff = login(client, "staff@demo.com")
        first_run = client.post("/api/staff/run-daily-route", headers=staff).json()
        assert first_run["notifications_created"] >= 1
        second_run = client.post("/api/staff/run-daily-route", headers=staff).json()
        assert second_run["notifications_created"] == 0

        notifications = client.get("/api/me/notifications", headers=citizen).json()
        assert any(item["kind"] == "dose_overdue" for item in notifications)

        units = client.get("/api/units").json()
        target_unit = next(unit for unit in units if "Jardim Camburi" in unit["name"])

        request_payload = {"record_id": overdue["id"], "unit_id": target_unit["id"]}
        response = client.post("/api/me/appointments", json=request_payload, headers=citizen)
        assert response.status_code == 200, response.text
        request = response.json()
        assert request["status"] == "requested"

        pending_records = client.get("/api/me/records", headers=citizen).json()
        pending_record = next(item for item in pending_records if item["id"] == overdue["id"])
        assert pending_record["pending_request"] is True
        assert pending_record["status"] == "overdue"

        duplicate = client.post("/api/me/appointments", json=request_payload, headers=citizen)
        assert duplicate.status_code == 409

        ubs = login(client, "ubs@demo.com")
        queue = client.get("/api/ubs/requests?status=requested", headers=ubs).json()
        assert any(item["id"] == request["id"] for item in queue)

        scheduled_at = (datetime.now() + timedelta(days=3)).replace(microsecond=0).isoformat()
        confirmed = client.post(
            f"/api/ubs/requests/{request['id']}/confirm",
            json={"scheduled_at": scheduled_at},
            headers=ubs,
        )
        assert confirmed.status_code == 200, confirmed.text
        assert confirmed.json()["status"] == "confirmed"

        records_after = client.get("/api/me/records", headers=citizen).json()
        updated = next(record for record in records_after if record["id"] == overdue["id"])
        assert updated["status"] == "scheduled"

        notifications = client.get("/api/me/notifications", headers=citizen).json()
        assert any(item["kind"] == "appointment_confirmed" for item in notifications)

    def test_p2_refusal_path(self, client: TestClient) -> None:
        citizen = login(client, "cidadao@demo.com")
        records = client.get("/api/me/records", headers=citizen).json()
        due_record = next(record for record in records if record["status"] == "due")
        units = client.get("/api/units").json()
        target_unit = next(unit for unit in units if "Jardim Camburi" in unit["name"])

        response = client.post(
            "/api/me/appointments",
            json={"record_id": due_record["id"], "unit_id": target_unit["id"]},
            headers=citizen,
        )
        assert response.status_code == 200
        request_id = response.json()["id"]

        ubs = login(client, "ubs@demo.com")
        refused = client.post(
            f"/api/ubs/requests/{request_id}/refuse",
            json={"reason": "Agenda sem vagas nesta semana"},
            headers=ubs,
        )
        assert refused.status_code == 200
        assert refused.json()["status"] == "refused"

        notifications = client.get("/api/me/notifications", headers=citizen).json()
        assert any(item["kind"] == "appointment_refused" for item in notifications)

    def test_citizen_issue_goes_through_curation_and_back(self, client: TestClient) -> None:
        citizen = login(client, "cidadao@demo.com")
        units = client.get("/api/units").json()
        unit = units[0]
        created = client.post(
            "/api/me/issues",
            json={
                "unit_id": unit["id"],
                "description": "O horário de funcionamento no app está diferente da placa da unidade.",
            },
            headers=citizen,
        )
        assert created.status_code == 200
        issue_id = created.json()["id"]

        staff = login(client, "staff@demo.com")
        issues = client.get("/api/staff/issues?status=open", headers=staff).json()
        assert any(item["id"] == issue_id for item in issues)

        resolved = client.post(
            f"/api/staff/issues/{issue_id}/resolve",
            json={"note": "Horário corrigido com a equipe da unidade."},
            headers=staff,
        )
        assert resolved.status_code == 200
        assert resolved.json()["status"] == "resolved"

        notifications = client.get("/api/me/notifications", headers=citizen).json()
        assert any(item["kind"] == "issue_resolved" for item in notifications)
