from sqlalchemy import select, update, func, or_, Update
from sqlalchemy.orm import Session
import datetime as dt

import backend.connection.v1.models as models
from backend.timestamps import current_time


def join_group_via_invite_code(user_id: int, invite_code: str, db_session: Session) -> tuple[bool, str]:
    
    TIMESTAMP = func.now()
    
    invite_data = db_session.execute(
        select(
            models.Invite.group_id,
            models.Invite.assigned_role_id,
        ).where(
            models.Invite.invite_code == invite_code,
            models.Invite.is_active == True,
            models.Invite.expires_at > TIMESTAMP,
            or_(
                func.coalesce(models.Invite.current_uses, 0) < models.Invite.max_uses,
                models.Invite.max_uses.is_(None),
            )
        )
    ).one_or_none()
    
    if invite_data is None:
        return (False, "Invite Code Invalid")
    
    is_already_in_db = db_session.execute(
        select(
            models.GroupMember.user_id
        ).where(
            models.GroupMember.user_id == user_id,
            models.GroupMember.group_id == invite_data.group_id,
            models.GroupMember.left_at.is_(None)
        )
    ).first()
    
    if is_already_in_db is not None:
        return (False, "Already Added")
    
    join_entry = models.GroupMember(
        user_id= user_id,
        group_id= invite_data.group_id,
        role_id= invite_data.assigned_role_id,
        joined_at= current_time()
    )
    
    update_invite_count = db_session.execute(
        update(
            models.Invite
        ).where(
            models.Invite.invite_code == invite_code,
            models.Invite.is_active == True,
            models.Invite.expires_at > TIMESTAMP,
            or_(
                func.coalesce(models.Invite.current_uses, 0) < models.Invite.max_uses,
                models.Invite.max_uses.is_(None),
            )
        ).values(
            current_uses = func.coalesce(
                models.Invite.current_uses, 0
            ) + 1
        )
    )
    
    if update_invite_count.rowcount == 0:
        db_session.rollback()
        return (False, "Invite Code Invalid")
    
    db_session.add(join_entry)
    db_session.commit()
    return (True, "Success")
        

def leave_group(user_id: int, group_id: int, db_session: Session):
    raise NotImplementedError


def remove_user_from_group(user_id: int, group_id: int, db_session: Session):
    raise NotImplementedError