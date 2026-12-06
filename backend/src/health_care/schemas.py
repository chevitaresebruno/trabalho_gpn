"""Input schemas (validated by Pydantic). Outputs are assembled in presenters."""

from __future__ import annotations

from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field


class LoginIn(BaseModel):
    email: str
    password: str


class AppointmentCreateIn(BaseModel):
    record_id: int
    unit_id: int


class ConfirmIn(BaseModel):
    scheduled_at: datetime


class RefuseIn(BaseModel):
    reason: str = Field(min_length=3, max_length=300)


class ResolveIssueIn(BaseModel):
    note: str = Field(min_length=3, max_length=2000)


class DataIssueIn(BaseModel):
    unit_id: int | None = None
    campaign_id: int | None = None
    description: str = Field(min_length=10, max_length=2000)


class UnitPublishIn(BaseModel):
    published: bool


class UbsAssignIn(BaseModel):
    ubs_id: int
