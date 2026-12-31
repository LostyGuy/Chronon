from datetime import datetime, timedelta, timezone

from fastapi import APIRouter, Depends, HTTPException, Query, status
from fastapi.responses import JSONResponse
from pydantic import BaseModel
from sqlalchemy import or_, select
from sqlalchemy.orm import Session

from backend.app.v1.services.groups.group_invitations import generate_invite_code
from backend.app.v1.services.event_details import ClassType, event_to_json, set_details
from backend.connection.v1.connection import get_db
import backend.connection.v1.models as models
from backend.security.v1.user_access import require_role

router = APIRouter()


class GroupEventCreateRequest(BaseModel):
    title: str
    type: ClassType = "lecture"
    subgroup: str = "Wszystkie"
    start: str
    end: str
    room: str = ""
    building: str = ""
    instructor: str = ""
    notes: str = ""
    is_repeating: bool = False
    repeat_pattern: str = "none"
    send_notification: bool = True


@router.get("", response_class=JSONResponse)
async def list_user_groups(
    db_session: Session = Depends(get_db),
    user: models.User = Depends(require_role(1, 2)),
) -> JSONResponse:
    """List all groups/schedules the authenticated user belongs to."""
    groups = (
        db_session.execute(
            select(models.Group)
            .join(
                models.GroupMember,
                models.GroupMember.group_id == models.Group.group_id,
            )
            .where(models.GroupMember.user_id == user.user_id)
        )
        .scalars()
        .all()
    )
    subgroups: dict[int, set[str]] = {}
    rows = db_session.execute(
        select(models.Schedule.group_id, models.EventDetails.subgroup)
        .join(models.Event, models.Event.schedule_id == models.Schedule.schedule_id)
        .join(models.EventDetails, models.EventDetails.event_id == models.Event.event_id)
        .where(models.Schedule.group_id.in_([g.group_id for g in groups]))
        .distinct()
    )
    for group_key, subgroup in rows:
        if subgroup != "Wszystkie":
            subgroups.setdefault(group_key, set()).add(subgroup)

    return JSONResponse(
        content=[
            {
                "id": str(g.unique_uuid),
                "name": g.name,
                "university": "",
                "invite_code": "",
                "subgroups": ["Wszystkie", *sorted(subgroups.get(g.group_id, ()))],
            }
            for g in groups
        ]
    )


@router.get("/{group_id}/events", response_class=JSONResponse)
async def list_group_events(
    group_id: str,
    week_start: str | None = Query(default=None),
    db_session: Session = Depends(get_db),
    user: models.User = Depends(require_role(1, 2)),
) -> JSONResponse:
    """List events for a group, optionally filtered to a 7-day week."""
    member = db_session.execute(
        select(models.GroupMember)
        .join(
            models.Group,
            models.Group.group_id == models.GroupMember.group_id,
        )
        .where(
            models.Group.unique_uuid == group_id,
            models.GroupMember.user_id == user.user_id,
        )
    ).scalar_one_or_none()
    if member is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Group not found",
        )

    stmt = (
        select(models.Event)
        .join(
            models.Schedule,
            models.Schedule.schedule_id == models.Event.schedule_id,
        )
        .where(models.Schedule.group_id == member.group_id)
    )
    if week_start:
        start_dt = datetime.fromisoformat(week_start.replace("Z", "+00:00"))
        end_dt = start_dt + timedelta(days=7)
        # The app expands repeating events itself, so it needs all of them.
        stmt = stmt.where(
            or_(
                models.Event.is_repeating,
                (models.Event.start_at >= start_dt) & (models.Event.start_at < end_dt),
            )
        )

    events = db_session.execute(stmt).scalars().all()
    return JSONResponse(content=[event_to_json(ev, group_id) for ev in events])


@router.post("/{group_id}/events", response_class=JSONResponse)
async def create_group_event(
    group_id: str,
    body: GroupEventCreateRequest,
    db_session: Session = Depends(get_db),
    user: models.User = Depends(require_role(1, 2, 3)),
) -> JSONResponse:
    """Create an event in the schedule belonging to the given group."""
    member = db_session.execute(
        select(models.GroupMember)
        .join(
            models.Group,
            models.Group.group_id == models.GroupMember.group_id,
        )
        .where(
            models.Group.unique_uuid == group_id,
            models.GroupMember.user_id == user.user_id,
        )
    ).scalar_one_or_none()
    if member is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Group not found",
        )

    schedule = db_session.execute(
        select(models.Schedule).where(models.Schedule.group_id == member.group_id)
    ).scalar_one_or_none()
    if schedule is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Schedule not found for group",
        )

    color_id = db_session.execute(
        select(models.Color.highlight_color_id).limit(1)
    ).scalar_one_or_none()
    if color_id is None:
        default_color = models.Color(name="Default", hex_code="#3B82F6")
        db_session.add(default_color)
        db_session.flush()
        color_id = default_color.highlight_color_id

    start_dt = datetime.fromisoformat(body.start.replace("Z", "+00:00"))
    end_dt = datetime.fromisoformat(body.end.replace("Z", "+00:00"))
    new_event = models.Event(
        schedule_id=schedule.schedule_id,
        title=body.title,
        description=body.notes,
        start_at=start_dt,
        end_at=end_dt,
        color_id=color_id,
        is_repeating=body.is_repeating,
        repeat_pattern=body.repeat_pattern,
        status="active",
        created_by=user.user_id,
    )
    set_details(new_event, body.model_dump())
    db_session.add(new_event)
    db_session.commit()
    db_session.refresh(new_event)

    return JSONResponse(
        status_code=status.HTTP_201_CREATED,
        content=event_to_json(new_event, group_id),
    )


@router.post("/{group_id}/invite", response_class=JSONResponse)
async def create_group_invite(
    group_id: str,
    db_session: Session = Depends(get_db),
    user: models.User = Depends(require_role(1, 2, 3)),
) -> JSONResponse:
    """Generate a new invite code for the given group."""
    member = db_session.execute(
        select(models.GroupMember)
        .join(
            models.Group,
            models.Group.group_id == models.GroupMember.group_id,
        )
        .where(
            models.Group.unique_uuid == group_id,
            models.GroupMember.user_id == user.user_id,
        )
    ).scalar_one_or_none()
    if member is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Group not found",
        )
    code = generate_invite_code(
        group_id=member.group_id,
        assigned_role_id=1,
        max_uses=None,
        expires_at=None,
        created_by=user.user_id,
        db_session=db_session,
    )
    if not isinstance(code, str):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Invite code creation failed",
        )
    return JSONResponse(
        status_code=status.HTTP_201_CREATED,
        content={"invite_code": code},
    )


class GroupJoinRequest(BaseModel):
    invite_code: str


@router.post("/join", response_class=JSONResponse)
async def join_group_by_invite(
    body: GroupJoinRequest,
    db_session: Session = Depends(get_db),
    user: models.User = Depends(require_role(1, 2, 3)),
) -> JSONResponse:
    """Join a group using its invite code (full UUID or 8-char prefix)."""
    code = body.invite_code.strip()
    if not code:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invite code is required",
        )
    invite = db_session.execute(
        select(models.Invite).where(models.Invite.invite_code == code)
    ).scalar_one_or_none()
    if invite is not None:
        group = db_session.execute(
            select(models.Group).where(models.Group.group_id == invite.group_id)
        ).scalar_one_or_none()
        assigned_role_id = invite.assigned_role_id
    else:
        group = db_session.execute(
            select(models.Group).where(models.Group.unique_uuid.ilike(f"{code}%"))
        ).scalar_one_or_none()
        assigned_role_id = 1
    if group is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Invalid invite code",
        )
    existing = db_session.execute(
        select(models.GroupMember).where(
            models.GroupMember.group_id == group.group_id,
            models.GroupMember.user_id == user.user_id,
        )
    ).scalar_one_or_none()
    if existing is None:
        db_session.add(
            models.GroupMember(
                user_id=user.user_id,
                group_id=group.group_id,
                role_id=assigned_role_id,
                joined_at=datetime.now(timezone.utc),
            )
        )
        db_session.commit()
    return JSONResponse(
        status_code=status.HTTP_200_OK,
        content={
            "id": str(group.unique_uuid),
            "name": group.name,
            "university": "",
            "invite_code": code.upper(),
            "subgroups": ["Wszystkie"],
        },
    )


@router.post("/add_user", response_class=JSONResponse)
async def add_to_calendar_request():
    """
    Add a user to a calendar request.
    
    Note: This endpoint is not yet implemented.
    """
    raise NotImplementedError
