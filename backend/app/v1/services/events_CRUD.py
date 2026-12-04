from typing import cast
from sqlalchemy import select, update, delete
from sqlalchemy.orm import Session
from sqlalchemy.engine import CursorResult
import datetime as dt

import backend.connection.v1.models as models


def add_event(schedule_id: int, title: str,description: str, start_at: dt.datetime, end_at: dt.datetime, color_id: int, is_repeating: bool, repeat_pattern: str, created_by: int, db_session: Session) -> bool:
    
    new_event = models.Event(
        schedule_id= schedule_id,
        title= title,
        description= description,
        start_at= start_at,
        end_at= end_at,
        color_id= color_id,
        is_repeating= is_repeating,
        repeat_pattern= repeat_pattern,
        created_by= created_by,
    )
    db_session.add(new_event)
    db_session.commit()
    return True

def read_event(schedule_id: int, event_id: int, db_session: Session) -> models.Event | None:
    
    
    event_data = db_session.execute(
        select(
            models.Event
        ).where(
            models.Event.schedule_id == schedule_id,
            models.Event.event_id == event_id
        )
    ).scalar_one_or_none()
    
    return event_data

def update_event(event_id: int, schedule_id: int, title: str | None,description: str | None, start_at: dt.datetime | None, end_at: dt.datetime | None, color_id: int | None, is_repeating: bool | None, repeat_pattern: str | None, db_session: Session) -> bool:
    
    changes: dict = {}
    
    if title is not None: 
        changes["title"] = title
    if description is not None: 
        changes["description"] = description
    if start_at is not None: 
        changes["start_at"] = start_at
    if end_at is not None: 
        changes["end_at"] = end_at
    if color_id is not None: 
        changes["color_id"] = color_id
    if is_repeating is not None: 
        changes["is_repeating"] = is_repeating    
    if repeat_pattern is not None: 
        changes["repeat_pattern"] = repeat_pattern
    
    result = cast(
        CursorResult,
        db_session.execute(
            update(models.Event).where(
                models.Event.schedule_id == schedule_id,
                models.Event .event_id == event_id
            ).values(
                **changes
            )
        )
    )
    db_session.commit()
    return result.rowcount > 0

def delete_event(event_id: int, schedule_id: int, db_session: Session) -> bool:
    
    result = cast(
        CursorResult,
        db_session.execute(
            delete(models.Event).where(
                models.Event.event_id == event_id,
                models.Event.schedule_id == schedule_id
            )
        )
    )
    db_session.commit()
    return result.rowcount > 0
