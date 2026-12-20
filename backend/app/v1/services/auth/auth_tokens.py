import os
import secrets

import jwt
from datetime import timedelta
from sqlalchemy import select, update
from sqlalchemy.orm import Session

import backend.connection.v1.models as models 
from backend.security.v1.hashing import hash_string
from backend.timestamps import current_time, current_timestamp
from backend.logging import current_function, log_info, log_error
from backend.config import get_environmental_variables

REFRESH_LIFESPAN = timedelta(days=30)
ACCESS_LIFESPAN = timedelta(minutes=15)
SECRET_KEY = get_environmental_variables("SECRET_KEY")
ALGORITHM = get_environmental_variables("ALGORITHM")

def create_refresh_token(user_id:int, device_name:str | None, ip_address: str, db_session: Session, commit: bool = True) -> str | None:
    
    raw_token: str = secrets.token_urlsafe(64)
    token_hash: str = hash_string(raw_token)
    

    token = models.RefreshToken(
        user_id = user_id,
        token_hash = token_hash,
        expire_at = str(current_time() + REFRESH_LIFESPAN),
        device_name = device_name,
        ip_address = ip_address,
    )
    db_session.add(token)
    db_session.commit() if commit else None

    return raw_token
    

def update_refresh_token(raw_token: str, db_session: Session) -> str | None:
    
    token_hash: str = hash_string(raw_token)
    
    current_token = db_session.execute(
        select(
            models.RefreshToken
        ).where(
            models.RefreshToken.token_hash == token_hash,
            models.RefreshToken.expire_at > current_time(), 
            models.RefreshToken.is_revoked == False
        )
    ).scalar_one_or_none()
    
    if current_token is None:
        raise ValueError("Refresh token not found, expired, or already revoked")
    
    current_token.is_revoked = True
    new_raw_token = create_refresh_token(
        user_id = current_token.user_id,
        device_name = current_token.device_name,
        ip_address = current_token.ip_address,
        db_session = db_session,
        commit= False,
    )
    db_session.commit()
    return new_raw_token

    
def revoke_refresh_token(raw_token: str, db_session) -> None:
    
    token_hash: str = hash_string(raw_token)
    
    current_token = db_session.execute(
        select(models.RefreshToken).where(
            models.RefreshToken.token_hash == token_hash, 
            models.RefreshToken.is_revoked == False,
        )
    )
    current_token = current_token.scalar_one_or_none()
    
    if current_token is None:
        raise ValueError("Refresh token not found or already revoked")
    
    current_token.is_revoked = True
    db_session.commit()


def revoke_all_refresh_tokens(user_id: int, db_session, commit: bool = True) -> None:

    db_session.execute(
        update(models.RefreshToken).where(
            models.RefreshToken.user_id == user_id,
            models.RefreshToken.is_revoked == False,
        ).values(is_revoked = True)
    )
    
    db_session.commit() if commit else None


def create_access_token(user_id: int) -> str:

    timestamp = current_timestamp()
    
    payload = {
        "sub": str(user_id),
        "iat": int(timestamp),
        "exp": int(timestamp + int(ACCESS_LIFESPAN.total_seconds())),
    }
    
    return jwt.encode(
        payload, 
        SECRET_KEY, 
        algorithm= ALGORITHM,
    )


def on_password_change(user_id: int, raw_token: str, db_session: Session):
    
    token_hash: str = hash_string(raw_token)
    
    current_token = db_session.execute(
        select(
            models.RefreshToken
        ).where(
            models.RefreshToken.token_hash == token_hash,
            models.RefreshToken.expire_at > current_time(), 
            models.RefreshToken.is_revoked == False,
        ).with_for_update()
    ).scalar_one_or_none()
    
    if current_token is None:
        raise ValueError("Refresh token not found, expired, or already revoked")
    
    if current_token.user_id != user_id:
        raise ValueError("Refresh token does not belong to the specified user")
    
    user_ip_address = current_token.ip_address
    user_device_name = current_token.device_name
    
    revoke_all_refresh_tokens(
        user_id, 
        db_session, 
        commit = False
    )
    
    new_raw_refresh = create_refresh_token(
        user_id = user_id,
        device_name = user_device_name,
        ip_address = user_ip_address,
        db_session = db_session,
        commit= False
    )
    
    db_session.commit()
    
    return {
        "access_token" : create_access_token(user_id),
        "refresh_token" : new_raw_refresh,
    }
