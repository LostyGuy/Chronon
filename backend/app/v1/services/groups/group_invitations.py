import secrets
from datetime import datetime

from sqlalchemy.orm import Session
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError

import backend.connection.v1.models as models


def generate_invite_code(group_id: int, max_uses: int | None, created_by: int, expires_at: datetime, db_session: Session, assigned_role_id: int = 2) -> str | bool:
    
    MAX_RETRIES = 5
    
    for _ in range(MAX_RETRIES):
        unique_code: str = secrets.token_hex(3)
        
        is_taken: int | None = db_session.execute(
            select(
                models.Invite.invite_id
            ).where(
                models.Invite.invite_code == unique_code
            )
        ).scalar_one_or_none()
        
        if is_taken is not None:
            continue
            
        new_invite_code = models.Invite(
            group_id= group_id,
            assigned_role_id= assigned_role_id,
            is_active= True,
            invite_code= unique_code,
            max_uses= max_uses,
            created_by= created_by,
            expires_at= expires_at
        )
        
        db_session.add(new_invite_code)
        try:
            db_session.commit()
            return unique_code
        except IntegrityError:
            db_session.rollback()
            
    return False
