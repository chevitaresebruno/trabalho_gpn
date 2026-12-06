"""Unit tests for the P1 validation rules against the shipped fixtures."""

from __future__ import annotations

from health_care.ingestion.rules import (
    GRANDE_VITORIA_BBOX,
    normalize_osm_feature,
    normalize_sesa_campaign,
)
from health_care.ingestion.runner import load_osm, load_sesa


class TestOsmRules:
    def test_valid_feature_is_normalized(self) -> None:
        feature = {
            "type": "Feature",
            "id": "osm:ubs-teste",
            "geometry": {"type": "Point", "coordinates": [-40.29, -20.30]},
            "properties": {
                "name": "UBS Teste",
                "unit_type": "ubs",
                "address": "Rua A, 1",
                "neighborhood": "Centro",
                "city": "Vitória",
                "services": ["Vacinação"],
                "opening_hours": "07h às 17h",
            },
        }
        unit, problems = normalize_osm_feature(feature)
        assert problems == []
        assert unit is not None
        assert unit.name == "UBS Teste"
        assert unit.external_id == "osm:ubs-teste"

    def test_outside_bbox_is_rejected(self) -> None:
        feature = {
            "type": "Feature",
            "geometry": {"type": "Point", "coordinates": [-46.63, -23.55]},
            "properties": {"name": "UBS fora"},
        }
        unit, problems = normalize_osm_feature(feature)
        assert unit is None
        assert any("fora da área" in problem for problem in problems)

    def test_missing_name_and_geometry_are_rejected(self) -> None:
        unit, problems = normalize_osm_feature({"type": "Feature"})
        assert unit is None
        assert problems

    def test_bbox_covers_the_capital(self) -> None:
        lon_min, lat_min, lon_max, lat_max = GRANDE_VITORIA_BBOX
        assert lon_min < -40.28 < lon_max
        assert lat_min < -20.31 < lat_max

    def test_fixture_contains_an_invalid_record_for_curation(self) -> None:
        payload = load_osm()
        invalid = [
            feature
            for feature in payload["features"]
            if normalize_osm_feature(feature)[0] is None
        ]
        assert len(invalid) == 1


class TestSesaRules:
    def test_valid_campaign_is_normalized(self) -> None:
        campaign, problems = normalize_sesa_campaign(
            {
                "external_id": "sesa:teste",
                "name": "Campanha X",
                "vaccine": "Influenza",
                "starts_on": "2026-01-01",
                "ends_on": "2026-12-31",
            }
        )
        assert problems == []
        assert campaign is not None
        assert campaign.ends_on.isoformat() == "2026-12-31"

    def test_inverted_period_is_rejected(self) -> None:
        campaign, problems = normalize_sesa_campaign(
            {
                "name": "Campanha invertida",
                "vaccine": "Influenza",
                "starts_on": "2026-12-20",
                "ends_on": "2026-12-01",
            }
        )
        assert campaign is None
        assert any("invertido" in problem for problem in problems)

    def test_invalid_dates_are_rejected(self) -> None:
        _, problems = normalize_sesa_campaign(
            {"name": "X", "vaccine": "Y", "starts_on": "ontem", "ends_on": "hoje"}
        )
        assert problems

    def test_fixture_contains_an_invalid_record_for_curation(self) -> None:
        payload = load_sesa()
        invalid = [
            raw for raw in payload["campaigns"] if normalize_sesa_campaign(raw)[0] is None
        ]
        assert len(invalid) == 1
