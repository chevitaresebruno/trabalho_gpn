from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.orm import Session

from health_care.db import get_session
from health_care.deps import get_current_user
from health_care.models import Notification, User
from health_care.presenters import notification_dict

router = APIRouter(prefix="/me", tags=["notificações"])


@router.get("/notifications")
def my_notifications(
    user: User = Depends(get_current_user), session: Session = Depends(get_session)
) -> list[dict]:
    notifications = session.scalars(
        select(Notification)
        .where(Notification.user_id == user.id)
        .order_by(Notification.created_at.desc())
    ).all()
    return [notification_dict(item) for item in notifications]


@router.post("/notifications/{notification_id}/read")
def mark_notification_read(
    notification_id: int,
    user: User = Depends(get_current_user),
    session: Session = Depends(get_session),
) -> dict:
    notification = session.get(Notification, notification_id)
    if notification is None or notification.user_id != user.id:
        raise HTTPException(status_code=404, detail="Notificação não encontrada")
    notification.read_at = datetime.now(timezone.utc)
    session.commit()
    return notification_dict(notification)
