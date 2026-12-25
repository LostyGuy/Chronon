from fastapi import Depends, status
from fastapi.responses import JSONResponse
from sqlalchemy import select, join
from sqlalchemy.orm import Session

#----
from backend.app.v1.schemas.events import EventCreationSchema, EventDetailsSchema, EventUpdateSchema

import backend.connection.v1.models as models

def can_manage_events(user: models.User, event_details: EventCreationSchema | EventDetailsSchema | EventUpdateSchema, db_session: Session) -> bool:
    
    #---- Since all event schemes has .schedule_id I can reuse same logic for them ----
    
    users_schedules = db_session.execute(
        select(
            models.Schedule.schedule_id
        ).select_from(
            join(
                models.Schedule,
                models.Group,
                models.Schedule.group_id == models.Group.unique_uuid,
            ).join(
                models.GroupMember,
                models.Group.group_id == models.GroupMember.group_id,
            )
        ).where(
            models.GroupMember.user_id == user.user_id,
            models.Schedule.schedule_id == event_details.schedule_id,
            models.GroupMember.left_at.is_(None)
        )
    ).one_or_none()

    if users_schedules is None:
        return False
    else:
        return True
