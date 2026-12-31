from datetime import datetime, timedelta, timezone

from fastapi import APIRouter, Depends, HTTPException, Query, status
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field
from sqlalchemy import or_, select
from sqlalchemy.orm import Session

from backend.app.v1.services.groups.group_invitations import generate_invite_code
from backend.app.v1.services.auth.auth_groups import join_group_via_invite_code
from backend.app.v1.services.groups.ownership import own_group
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
    color_id: int = 0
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
                "is_creator": g.created_by == user.user_id,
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

    start_dt = datetime.fromisoformat(body.start.replace("Z", "+00:00"))
    end_dt = datetime.fromisoformat(body.end.replace("Z", "+00:00"))
    new_event = models.Event(
        schedule_id=schedule.schedule_id,
        title=body.title,
        description=body.notes,
        start_at=start_dt,
        end_at=end_dt,
        color_id=body.color_id or None,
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


class InviteCreateRequest(BaseModel):
    max_uses: int | None = Field(default=None, ge=1, le=10000)  # None = unlimited
    days: int = Field(default=30, ge=1, le=365)


@router.get("/{group_id}/invites", response_class=JSONResponse)
def list_group_invites(
    group_id: str,
    db_session: Session = Depends(get_db),
    user: models.User = Depends(require_role(1, 2, 3)),
) -> JSONResponse:
    """Codes that have not been revoked. Creator only."""
    group = own_group(group_id, user, db_session)
    invites = db_session.execute(
        select(models.Invite)
        .where(models.Invite.group_id == group.group_id, models.Invite.is_active.is_(True))
        .order_by(models.Invite.created_at.desc())
    ).scalars()
    return JSONResponse(
        content=[
            {
                "id": i.invite_id,
                "code": i.invite_code,
                "max_uses": i.max_uses,
                "current_uses": i.current_uses or 0,
                "expires_at": i.expires_at.isoformat(),
            }
            for i in invites
        ]
    )


@router.post("/{group_id}/invite", response_class=JSONResponse)
def create_group_invite(
    group_id: str,
    body: InviteCreateRequest,
    db_session: Session = Depends(get_db),
    user: models.User = Depends(require_role(1, 2, 3)),
) -> JSONResponse:
    """Generate a new invite code. Creator only."""
    group = own_group(group_id, user, db_session)
    code = generate_invite_code(
        group_id=group.group_id,
        assigned_role_id=1,
        max_uses=body.max_uses,
        expires_at=datetime.now(timezone.utc) + timedelta(days=body.days),
        created_by=user.user_id,
        db_session=db_session,
    )
    if not isinstance(code, str):
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Invite code creation failed",
        )
    return JSONResponse(
        status_code=status.HTTP_201_CREATED,
        content={"invite_code": code},
    )


@router.post("/{group_id}/invites/{invite_id}/revoke", response_class=JSONResponse)
def revoke_group_invite(
    group_id: str,
    invite_id: int,
    db_session: Session = Depends(get_db),
    user: models.User = Depends(require_role(1, 2, 3)),
) -> JSONResponse:
    group = own_group(group_id, user, db_session)
    invite = db_session.get(models.Invite, invite_id)
    if invite is None or invite.group_id != group.group_id:
        raise HTTPException(status.HTTP_404_NOT_FOUND, detail="Code not found")
    invite.is_active = False
    db_session.commit()
    return JSONResponse(content={"ok": True})


@router.post("/{group_id}/leave", response_class=JSONResponse)
def leave_calendar(
    group_id: str,
    db_session: Session = Depends(get_db),
    user: models.User = Depends(require_role(1, 2, 3)),
) -> JSONResponse:
    memberships = db_session.execute(
        select(models.GroupMember)
        .join(models.Group, models.Group.group_id == models.GroupMember.group_id)
        .where(
            models.Group.unique_uuid == group_id,
            models.GroupMember.user_id == user.user_id,
        )
    ).scalars().all()
    if not memberships:
        raise HTTPException(status.HTTP_404_NOT_FOUND, detail="Group not found")
    for membership in memberships:
        db_session.delete(membership)
    db_session.commit()
    return JSONResponse(content={"ok": True})


class GroupJoinRequest(BaseModel):
    invite_code: str


@router.post("/join", response_class=JSONResponse)
def join_group_by_invite(
    body: GroupJoinRequest,
    db_session: Session = Depends(get_db),
    user: models.User = Depends(require_role(1, 2, 3)),
) -> JSONResponse:
    """Join a calendar with a code that is active, unexpired and not used up."""
    code = body.invite_code.strip().lower()  # codes are lowercase hex
    ok, message = join_group_via_invite_code(user.user_id, code, db_session)
    if not ok and message != "Already Added":
        raise HTTPException(status.HTTP_404_NOT_FOUND, detail="Invalid invite code")
    group = db_session.execute(
        select(models.Group)
        .join(models.Invite, models.Invite.group_id == models.Group.group_id)
        .where(models.Invite.invite_code == code)
    ).scalar_one()
    return JSONResponse(
        content={
            "id": str(group.unique_uuid),
            "name": group.name,
            "university": "",
            "invite_code": code,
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
