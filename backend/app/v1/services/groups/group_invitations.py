import secrets
from datetime import datetime
import datetime as dt

from sqlalchemy.orm import Session
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError

import backend.connection.v1.models as models


def generate_invite_code(group_id: int, max_uses: int | None, created_by: int, db_session: Session, expires_at: datetime | None = None, assigned_role_id: int = 2) -> str | bool:
    """
    Generates 6-character case sensitive invite code that has default lifespan of 30 days.
    
    Depending on the outcome function may return invite code (str) or boolean (False)
    """
    
    if expires_at is None:
        today_plus_month_timestamp = (dt.datetime.now(tz=dt.timezone.utc) + dt.timedelta(days=30))

        expires_at = dt.datetime(
            year= today_plus_month_timestamp.year,
            month= today_plus_month_timestamp.month,
            day= today_plus_month_timestamp.day,
            hour= today_plus_month_timestamp.hour,
            minute= today_plus_month_timestamp.minute,
            second= today_plus_month_timestamp.second,
            tzinfo= dt.timezone.utc
        )
    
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
