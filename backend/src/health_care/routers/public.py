from datetime import date

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import select
from sqlalchemy.orm import Session

from health_care.db import get_session
from health_care.models import Campaign, HealthUnit
from health_care.presenters import campaign_dict, unit_dict

router = APIRouter(tags=["consulta pública"])


@router.get("/healthz")
def healthz() -> dict:
    return {"status": "ok"}


@router.get("/units")
def list_units(
    q: str | None = None,
    unit_type: str | None = Query(default=None, alias="type"),
    city: str | None = None,
    session: Session = Depends(get_session),
) -> list[dict]:
    stmt = select(HealthUnit).where(HealthUnit.published.is_(True))
    if q:
        stmt = stmt.where(HealthUnit.name.ilike(f"%{q}%"))
    if unit_type:
        stmt = stmt.where(HealthUnit.type == unit_type)
    if city:
        stmt = stmt.where(HealthUnit.city == city)
    units = session.scalars(stmt.order_by(HealthUnit.name)).all()
    return [unit_dict(unit) for unit in units]


@router.get("/units/{unit_id}")
def get_unit(unit_id: int, session: Session = Depends(get_session)) -> dict:
    unit = session.get(HealthUnit, unit_id)
    if unit is None or not unit.published:
        raise HTTPException(status_code=404, detail="Unidade de saúde não encontrada")
    return unit_dict(unit)


@router.get("/campaigns")
def list_campaigns(session: Session = Depends(get_session)) -> list[dict]:
    today = date.today()
    campaigns = session.scalars(select(Campaign).order_by(Campaign.starts_on.desc())).all()
    return [campaign_dict(campaign, today) for campaign in campaigns]


@router.get("/campaigns/{campaign_id}")
def get_campaign(campaign_id: int, session: Session = Depends(get_session)) -> dict:
    campaign = session.get(Campaign, campaign_id)
    if campaign is None:
        raise HTTPException(status_code=404, detail="Campanha não encontrada")
    return campaign_dict(campaign, date.today())
