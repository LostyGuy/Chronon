import pytest
import datetime as dt

import backend.app.v1.services.events_CRUD as v1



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
    
    if event_data is not None:
        assert type(event_data.title) is str
        assert type(event_data.description) is str
        assert type(event_data.start_at) is dt.datetime
        assert type(event_data.end_at) is dt.datetime
    else:
        raise AssertionError("Test_Read_Event: Failed")

def test_update_event(db_session):
    
    is_success: bool = v1.update_event(
        event_id= 1,
        schedule_id= 1,
        title= "Updated Event",
        description= None,
        start_at= dt.datetime(year= 2026, month= 11, day= 2, hour= 10, minute= 30),
        end_at= dt.datetime(year= 2026, month= 11, day= 2, hour= 11, minute= 30),
        color_id= 2,
        is_repeating= None,
        repeat_pattern= None,
        db_session= db_session,
    )
    
    assert is_success is True


def test_delete_event(db_session):
    
    is_success = v1.delete_event(
        event_id= 1,
        schedule_id= 1,
        db_session= db_session
    )
    
    assert is_success is True
