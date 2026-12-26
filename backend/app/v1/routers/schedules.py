from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.responses import JSONResponse
from pydantic import BaseModel
from sqlalchemy import select
from sqlalchemy.orm import Session

from backend.app.v1.services.schedule_CRUD import create_schedule
from backend.connection.v1.connection import get_db
import backend.connection.v1.models as models
from backend.security.v1.user_access import require_role

router = APIRouter()


class ScheduleCreateRequest(BaseModel):
    name: str
    description: str = ""


@router.post("/create", response_class=JSONResponse)
async def create_schedule_endpoint(
    body: ScheduleCreateRequest,
    db_session: Session = Depends(get_db),
    user: models.User = Depends(require_role(1, 2, 3)),
) -> JSONResponse:
    """Create a new schedule and its underlying group."""
    created = create_schedule(
        name=body.name,
        description=body.description,
        created_by=user.user_id,
        db_session=db_session,
    )
    if not created:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Failed to create schedule",
        )
    schedule = db_session.execute(
        select(models.Schedule)
        .where(models.Schedule.created_by == user.user_id)
        .order_by(models.Schedule.schedule_id.desc())
    ).scalar_one()
    return JSONResponse(
        status_code=status.HTTP_201_CREATED,
        content={
            "id": str(schedule.group_id),
            "name": schedule.name,
            "description": schedule.description or "",
            "invite_code": "",
        },
    )

#! ---- Possible Schedule interactions ----
#? Create, Update, Delete Schedule
#? Get Schedule
#? Get, Post Schedule Setting - another router?
#? 

@router.put("/calendar_update_request", response_class=JSONResponse)
async def changes_to_calendar():
    """
    Handle a PUT request to update the calendar.
    """
    raise NotImplementedError

@router.get("/calendar_update_retrival", response_class=JSONResponse)
async def changes_from_calendars():
    """
    Retrieve calendar update changes.
    """
    raise NotImplementedError

@router.get("/weekly_schedule", response_class=JSONResponse)
async def weekly_schedule():
    """
    Retrieve the weekly schedule.
    """
    raise NotImplementedError