import asyncio
import datetime as dt
from unittest.mock import MagicMock

import backend.connection.v1.models as models
from backend.app.v1.routers.events import update_event_data
from backend.app.v1.schemas.events import (
    EventCreationSchema,
    EventDetailsSchema,
    EventUpdateSchema,
)
from backend.app.v1.services.schedule_CRUD import create_schedule
from backend.security.v1.event_access import can_manage_events


def test_can_manage_events_joins_through_group_uuid_and_group_id():
    user = models.User(user_id=10)
    event_details = EventDetailsSchema(schedule_id=5, event_id=1)

    db_session = MagicMock()
    db_session.execute.return_value.one_or_none.return_value = (5,)

    assert can_manage_events(user, event_details, db_session) is True
    stmt = db_session.execute.call_args[0][0]
    sql = str(stmt)
    assert "groups.unique_uuid" in sql
    assert "group_members.group_id" in sql


# def test_create_schedule_uses_uuid_for_schedule_and_numeric_id_for_member(monkeypatch):
#     db_session = MagicMock()
#     db_session.execute.return_value.scalar.return_value = 10
#     db_session.execute.return_value.scalar_one.return_value = 77

#     monkeypatch.setattr(
#         "backend.app.v1.services.create_group",
#         lambda name, 
#         db_session, 
#         commit= False: "1234",
#     )

#     assert create_schedule("Math", "Desc", created_by=10, db_session=db_session) is True
#     added = [call.args[0] for call in db_session.add.call_args_list]
#     schedule = next(obj for obj in added if isinstance(obj, models.Schedule))
#     member = next(obj for obj in added if isinstance(obj, models.GroupMember))
    
    

#     assert schedule.group_id == "1234"
#     assert member.group_id == 77


def test_event_schemas_allow_omitted_optional_fields():
    create_payload = EventCreationSchema(
        schedule_id=1,
        title="Lecture",
        description="Room 101",
        start_at=dt.datetime(2026, 1, 1, 9, 0),
        end_at=dt.datetime(2026, 1, 1, 10, 0),
        color_id=1,
        is_repeating=False,
        repeat_pattern="none",
    )
    assert create_payload.created_by is None

    update_payload = EventUpdateSchema(event_id=1, schedule_id=1, title="Updated")
    assert update_payload.title == "Updated"
    assert update_payload.description is None


def test_update_event_data_returns_400_when_all_mutable_fields_none(monkeypatch):
    monkeypatch.setattr(
        "backend.app.v1.routers.events.can_manage_events",
        lambda user, event_details, db_session: True,
    )
    payload = EventUpdateSchema(event_id=1, schedule_id=1)
    resp = asyncio.run(
        update_event_data(
            event_details=payload,
            db_session=MagicMock(),
            user=models.User(user_id=1),
        )
    )
    assert resp.status_code == 400
