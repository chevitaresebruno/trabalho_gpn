"""Health Care backend (module Saúde do superapp Cidadão Digital)."""

from __future__ import annotations


def main() -> None:
    import uvicorn

    from health_care.conf import load_from_env

    settings = load_from_env()
    print(f"Iniciando {settings.app_name} (API do módulo Saúde)...")
    uvicorn.run("health_care.main:app", host="0.0.0.0", port=8000)
