"""Validation and normalization rules for health data sources.

These mirror the "Regras de qualidade dos dados" business rule task of P1:
records outside the Grande Vitória bounding box, without a name, or with an
inconsistent campaign period must not be published; they become curation
items instead.
"""

from __future__ import annotations

import re
from dataclasses import dataclass
from datetime import date

# (lon_min, lat_min, lon_max, lat_max) — metropolitan region of Grande Vitória
GRANDE_VITORIA_BBOX = (-40.65, -20.55, -40.10, -20.10)

VALID_UNIT_TYPES = {"ubs", "upa"}


class SourceUnavailable(RuntimeError):
    """Raised when an adapter cannot reach its source (simulated or real)."""


@dataclass(frozen=True)
class NormalizedUnit:
    external_id: str
    name: str
    type: str
    address: str
    neighborhood: str
    city: str
    latitude: float
    longitude: float
    services: list[str]
    opening_hours: str


@dataclass(frozen=True)
class NormalizedCampaign:
    external_id: str
    name: str
    vaccine: str
    target_group: str
    starts_on: date
    ends_on: date
    unit_external_id: str | None


def _slug(value: str) -> str:
    normalized = re.sub(r"[^a-z0-9]+", "-", value.lower()).strip("-")
    return normalized[:80] or "sem-nome"


def _inside_bbox(lon: float, lat: float) -> bool:
    lon_min, lat_min, lon_max, lat_max = GRANDE_VITORIA_BBOX
    return lon_min <= lon <= lon_max and lat_min <= lat <= lat_max


def normalize_osm_feature(feature: dict) -> tuple[NormalizedUnit | None, list[str]]:
    problems: list[str] = []
    if feature.get("type") != "Feature":
        return None, ["geometria ausente: o item não é um GeoJSON Feature"]

    geometry = feature.get("geometry") or {}
    if geometry.get("type") != "Point":
        return None, ["geometria inválida: apenas Point é suportado"]
    coordinates = geometry.get("coordinates") or []
    if (
        not isinstance(coordinates, list)
        or len(coordinates) < 2
        or not all(isinstance(value, (int, float)) for value in coordinates[:2])
    ):
        return None, ["coordenadas inválidas"]
    longitude, latitude = float(coordinates[0]), float(coordinates[1])
    if not _inside_bbox(longitude, latitude):
        problems.append("coordenada fora da área de cobertura da Grande Vitória")

    properties = feature.get("properties") or {}
    name = str(properties.get("name") or "").strip()
    if not name:
        problems.append("nome da unidade ausente")

    unit_type = str(properties.get("unit_type") or "ubs").lower()
    if unit_type not in VALID_UNIT_TYPES:
        problems.append(f"tipo de unidade desconhecido: {unit_type!r}")

    if problems:
        return None, problems

    external_id = str(feature.get("id") or f"osm:{_slug(name)}")
    services = properties.get("services") or []
    if not isinstance(services, list):
        services = [str(services)]

    return (
        NormalizedUnit(
            external_id=external_id,
            name=name,
            type=unit_type,
            address=str(properties.get("address") or ""),
            neighborhood=str(properties.get("neighborhood") or ""),
            city=str(properties.get("city") or "Vitória"),
            latitude=latitude,
            longitude=longitude,
            services=[str(item) for item in services],
            opening_hours=str(properties.get("opening_hours") or "07h às 17h"),
        ),
        [],
    )


def normalize_sesa_campaign(raw: dict) -> tuple[NormalizedCampaign | None, list[str]]:
    problems: list[str] = []
    name = str(raw.get("name") or "").strip()
    vaccine = str(raw.get("vaccine") or "").strip()
    if not name:
        problems.append("nome da campanha ausente")
    if not vaccine:
        problems.append("vacina não informada")
    try:
        starts_on = date.fromisoformat(str(raw.get("starts_on")))
        ends_on = date.fromisoformat(str(raw.get("ends_on")))
    except ValueError:
        return None, problems + ["datas inválidas (use o formato AAAA-MM-DD)"]
    if ends_on < starts_on:
        problems.append("período invertido: término anterior ao início")
    if problems:
        return None, problems
    external_id = str(raw.get("external_id") or f"sesa:{_slug(name)}")
    return (
        NormalizedCampaign(
            external_id=external_id,
            name=name,
            vaccine=vaccine,
            target_group=str(raw.get("target_group") or ""),
            starts_on=starts_on,
            ends_on=ends_on,
            unit_external_id=(str(raw["unit_external_id"]) if raw.get("unit_external_id") else None),
        ),
        [],
    )
