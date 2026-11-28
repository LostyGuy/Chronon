import pytest
from sqlalchemy import select, insert
import datetime as dt

import backend.connection.v1.models as models
import backend.app.v1.services.events_CRUD as v1
from backend.logging import log_error


def test_event_creation(db_session):
    
    is_success = v1.add_event(
        schedule_id= 1,
        title= "New Event",
        description= "",
        start_at= dt.datetime(year= 2026, month= 11, day= 30, hour= 10, minute= 30),
        end_at= dt.datetime(year= 2026, month= 11, day= 30, hour= 11, minute= 0),
        color_id= 1,
        is_repeating= False,
        repeat_pattern= "",
        created_by= 1,
        db_session= db_session
    )
    
    assert is_success is True


def test_read_event(db_session):
    
    event_data = v1.read_event(
        schedule_id= 1,
        event_id= 1,
        db_session= db_session
    )
    
    assert type(event_data.title) is str
    assert type(event_data.description) is str
    assert type(event_data.start_at) is dt.datetime
    assert type(event_data.end_at) is dt.datetime

@pytest.mark.skip
def test_update_event(db_session):
    
    raise

@pytest.mark.skip
def test_delete_event(db_session):
    
    raise
