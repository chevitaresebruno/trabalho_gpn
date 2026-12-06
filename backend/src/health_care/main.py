"""FastAPI application factory."""

from __future__ import annotations

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from health_care.conf import load_from_env
from health_care.routers import auth, citizen, notifications, public, staff, ubs


def create_app() -> FastAPI:
    settings = load_from_env()
    app = FastAPI(
        title="Saúde Cidadã — API do módulo Saúde",
        description=(
            "Protótipo do módulo Saúde do superapp Cidadão Digital (trabalho de "
            "Gerência de Processos de Negócio). Cobre os processos P1 "
            "(publicação de dados oficiais) e P2 (acompanhamento vacinal)."
        ),
        version="0.1.0",
        docs_url="/api/docs",
        openapi_url="/api/openapi.json",
    )
    origins = [origin.strip() for origin in settings.cors_origins.split(",") if origin.strip()]
    app.add_middleware(
        CORSMiddleware,
        allow_origins=origins or ["*"],
        allow_methods=["*"],
        allow_headers=["*"],
    )
    for router in (
        auth.router,
        public.router,
        citizen.router,
        notifications.router,
        staff.router,
        ubs.router,
    ):
        app.include_router(router, prefix="/api")
    return app


app = create_app()
