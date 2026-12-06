from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from health_care.db import get_session
from health_care.deps import get_current_user
from health_care.models import User
from health_care.presenters import user_dict
from health_care.schemas import LoginIn
from health_care.security import create_access_token, verify_password

router = APIRouter(prefix="/auth", tags=["autenticação"])


@router.post("/login")
def login(payload: LoginIn, session: Session = Depends(get_session)) -> dict:
    email = payload.email.strip().lower()
    user = session.scalar(select(User).where(User.email == email))
    if user is None or not verify_password(payload.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED, detail="E-mail ou senha inválidos"
        )
    token = create_access_token(subject=str(user.id), role=user.role)
    return {"access_token": token, "token_type": "bearer", "user": user_dict(user)}


@router.get("/me")
def me(user: User = Depends(get_current_user)) -> dict:
    return user_dict(user)
