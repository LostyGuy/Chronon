import pytest
from fastapi.testclient import TestClient

import datetime as dt
import uuid

from sqlalchemy import select

import backend.app.main as main
import backend.connection.v1.connection as connection
import backend.connection.v1.models as models
from backend.security.v1.user_access import get_current_active_user

#!----Status Codes----
#   200 - OK
#   303 - See Other
#   404 - Error Found
#   405 - Method Not Allowed
#   500 - Internal Server Error


@pytest.mark.skip
def test_add_event_request(Client):
    raise NotImplementedError

@pytest.mark.parametrize("is_member, expected", [(True, 200), (False, 403)])
def test_delete_event_request(client, db_session, is_member, expected):
    user = db_session.execute(
        select(models.User).where(models.User.role_id.in_((1, 2)))
    ).scalars().first()
    group = models.Group(
        name="Delete test", unique_uuid=str(uuid.uuid4()), created_by=user.user_id
    )
    db_session.add(group)
    db_session.flush()
    schedule = models.Schedule(
        name="Delete test",
        status="active",
        group_id=group.group_id,
        created_by=user.user_id,
    )
    db_session.add(schedule)
    if is_member:
        db_session.add(
            models.GroupMember(
                user_id=user.user_id,
                group_id=group.group_id,
                role_id=user.role_id,
                joined_at=dt.datetime.now(dt.timezone.utc),
            )
        )
    db_session.flush()
    start = dt.datetime(2026, 1, 1, 9, 0, tzinfo=dt.timezone.utc)
    event = models.Event(
        schedule_id=schedule.schedule_id,
        title="Lecture",
        start_at=start,
        end_at=start + dt.timedelta(hours=1),
        color_id=db_session.execute(select(models.Color.highlight_color_id)).scalars().first(),
        created_by=user.user_id,
    )
    event.details = models.EventDetails(room="101")
    db_session.add(event)
    db_session.commit()
    event_id = event.event_id

    main.app.dependency_overrides[get_current_active_user] = lambda: user
    response = client.post(f"/api/v1/events/{event_id}/delete")

    assert response.status_code == expected
    remaining = db_session.execute(
        select(models.Event.event_id).where(models.Event.event_id == event_id)
    ).scalar_one_or_none()
    assert (remaining is None) == is_member

@pytest.mark.skip
def test_change_event_request(Client):
    raise NotImplementedError