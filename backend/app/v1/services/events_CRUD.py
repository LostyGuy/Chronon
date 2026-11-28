from sqlalchemy import select, insert
import datetime as dt

import backend.connection.v1.models as models


def add_event(schedule_id: int, title: str,description: str, start_at: dt.datetime, end_at: dt.datetime, color_id: int, is_repeating: bool, repeat_pattern: str, created_by: int, db_session) -> bool:
    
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

def read_event(schedule_id: int, event_id: int, db_session) -> models.Event | None:
    
    
    event_data = db_session.execute(
        select(
            models.Event
        ).where(
            models.Event.schedule_id == schedule_id,
            models.Event.event_id == event_id
        )
    ).scalar_one_or_none()
    
    return event_data

def update_event():
    raise

def delete_event():
    raise