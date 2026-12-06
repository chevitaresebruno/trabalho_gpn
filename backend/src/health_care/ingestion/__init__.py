"""Data ingestion for P1: fixture-backed SESA-ES and OpenStreetMap adapters."""

from health_care.ingestion.rules import (
    GRANDE_VITORIA_BBOX,
    NormalizedCampaign,
    NormalizedUnit,
    SourceUnavailable,
    normalize_osm_feature,
    normalize_sesa_campaign,
)
from health_care.ingestion.runner import load_osm, load_sesa, run_ingestion

__all__ = [
    "GRANDE_VITORIA_BBOX",
    "NormalizedCampaign",
    "NormalizedUnit",
    "SourceUnavailable",
    "normalize_osm_feature",
    "normalize_sesa_campaign",
    "load_osm",
    "load_sesa",
    "run_ingestion",
]
