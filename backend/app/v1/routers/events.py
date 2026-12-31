from fastapi import APIRouter, Depends, status, HTTPException
from fastapi.responses import JSONResponse
from pydantic import BaseModel

from sqlalchemy import select, join
from sqlalchemy.orm import Session

#----

from backend.app.v1.schemas.events import EventCreationSchema, EventDetailsSchema, EventUpdateSchema, EventPatchRequest
from backend.app.v1.services import add_event, read_event, update_event, delete_event

import backend.connection.v1.models as models
from backend.app.v1.services.event_details import set_details
from backend.connection.v1.connection import get_db

from backend.security.v1.user_access import require_role
from backend.security.v1.event_access import can_manage_events

router = APIRouter()

@router.patch("/{event_id}", response_class=JSONResponse)
async def patch_event(
    event_id: int,
    body: EventPatchRequest,
    db_session: Session = Depends(get_db),
    user: models.User = Depends(require_role(1, 2, 3)),
) -> JSONResponse:
    """Update an existing event's notes/details."""
    ev = db_session.execute(
        select(models.Event).where(models.Event.event_id == event_id)
    ).scalar_one_or_none()
    if ev is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Event not found",
        )
    member = db_session.execute(
        select(models.GroupMember)
        .join(
            models.Schedule,
            models.Schedule.group_id == models.GroupMember.group_id,
        )
        .where(
            models.Schedule.schedule_id == ev.schedule_id,
            models.GroupMember.user_id == user.user_id,
        )
    ).scalar_one_or_none()
    if member is None:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You do not have permission to modify this event",
        )
    if body.title:
        ev.title = body.title
    if body.notes is not None:
        ev.description = body.notes
    if body.is_repeating is not None:
        ev.is_repeating = body.is_repeating
    if body.repeat_pattern is not None:
        ev.repeat_pattern = body.repeat_pattern
    if body.color_id is not None:
        ev.color_id = body.color_id or None  # 0 clears the colour
    set_details(ev, body.model_dump())
    db_session.commit()
    return JSONResponse(status_code=status.HTTP_200_OK, content={"ok": True})

@router.post("/{event_id}/delete", response_class=JSONResponse)
async def delete_event_by_id(
    event_id: int,
    db_session: Session = Depends(get_db),
    user: models.User = Depends(require_role(1, 2)),
) -> JSONResponse:
    """Delete an event. The app knows only the event id, not the schedule id."""
    ev = db_session.execute(
        select(models.Event).where(models.Event.event_id == event_id)
    ).scalar_one_or_none()
    if ev is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Event not found",
        )
    member = db_session.execute(
        select(models.GroupMember.group_member_id)
        .join(
            models.Schedule,
            models.Schedule.group_id == models.GroupMember.group_id,
        )
        .where(
            models.Schedule.schedule_id == ev.schedule_id,
            models.GroupMember.user_id == user.user_id,
            models.GroupMember.left_at.is_(None),
        )
    ).first()
    if member is None:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You do not have permission to delete this event",
        )
    delete_event(
        event_id=event_id,
        schedule_id=ev.schedule_id,
        db_session=db_session,
    )
    return JSONResponse(status_code=status.HTTP_200_OK, content={"ok": True})

@router.post("/create", response_class= JSONResponse)
async def create_event(
    event_details: EventCreationSchema, 
    db_session: Session = Depends(get_db), 
    user: models.User = Depends(require_role(1, 2))
) -> JSONResponse:
    
    if can_manage_events(user, event_details, db_session) == False:
        raise HTTPException(
            status_code= status.HTTP_403_FORBIDDEN,
            detail= "You do not have permission to modify this schedule",
        )
    
    new_event = add_event(
        schedule_id= event_details.schedule_id,
        title= event_details.title,
        description= event_details.description,
        start_at= event_details.start_at,
        end_at= event_details.end_at,
        color_id= event_details.color_id,
        is_repeating= event_details.is_repeating,
        repeat_pattern= event_details.repeat_pattern,
        created_by= user.user_id,
        db_session= db_session
    )
    
    if new_event is True:
        return JSONResponse(
            content= {
                "details": "Event Created Successfully"
            },
            status_code= 201
        )
    else:
        return JSONResponse(
            content= {
                "details": "Event Creation Failed"
            },
            status_code= 400
        )
        
@router.get("/read", response_class= JSONResponse)
async def read_event_data(
    event_details: EventDetailsSchema, 
    db_session: Session = Depends(get_db), 
    user: models.User = Depends(require_role(1, 2))
) -> JSONResponse:
    
    if can_manage_events(user, event_details, db_session) == False:
        raise HTTPException(
            status_code= status.HTTP_403_FORBIDDEN,
            detail= "You do not have permission to modify this schedule",
        )
    
    event_data = read_event(
        schedule_id= event_details.schedule_id,
        event_id= event_details.event_id,
        db_session= db_session,
    )
    
    if event_data is not None:
        return JSONResponse(
            content= {
                "event_data": {
                    "title": event_data.title,
                    "description": event_data.description,
                    "start_at": event_data.start_at.isoformat(),
                    "end_at": event_data.end_at.isoformat(),
                    "color_id": event_data.color_id,
                    "is_repeating": event_data.is_repeating,
                    "repeat_pattern": event_data.repeat_pattern,
                    "created_by": event_data.created_by
                },
                "status": "Success"
            },
            status_code= 200
        )
    else:
        return JSONResponse(
            content= {
                "event_data": {},
                "status": "Failure"
            },
            status_code= 404
        )
        
@router.patch("/update", response_class= JSONResponse)
async def update_event_data(
    event_details: EventUpdateSchema, 
    db_session: Session = Depends(get_db), 
    user: models.User = Depends(require_role(1, 2))
) -> JSONResponse:
    
    if can_manage_events(user, event_details, db_session) == False:
            raise HTTPException(
                status_code= status.HTTP_403_FORBIDDEN,
                detail= "You do not have permission to modify this schedule",
            )

    if all(
        getattr(event_details, field) is None
        for field in (
            "title",
            "description",
            "start_at",
            "end_at",
            "color_id",
            "is_repeating",
            "repeat_pattern",
        )
    ):
        return JSONResponse(
            content={
                "details": "No fields to update",
                "status": "Failure",
            },
            status_code=400,
        )
    
    is_success = update_event(
        event_id= event_details.event_id,
        schedule_id= event_details.schedule_id,
        title= event_details.title,
        description= event_details.description,
        start_at= event_details.start_at,
        end_at= event_details.end_at,
        color_id= event_details.color_id,
        is_repeating= event_details.is_repeating,
        repeat_pattern= event_details.repeat_pattern,
        db_session= db_session
    )
    
    if is_success is True:
        return JSONResponse(
            content= {
                "details": "Event Update Successfull",
                "status": "Success"
            },
            status_code= 201
        )
    else:
        return JSONResponse(
            content= {
                "details": "Event Update Failed",
                "status": "Failure"
            },
            status_code= 400
        )

@router.post("/delete", response_class= JSONResponse)
async def delete_event_data(
    event_details: EventDetailsSchema, 
    db_session: Session = Depends(get_db), 
    user: models.User = Depends(require_role(1, 2))
) -> JSONResponse:
    
    if can_manage_events(user, event_details, db_session) == False:
        raise HTTPException(
            status_code= status.HTTP_403_FORBIDDEN,
            detail= "You do not have permission to modify this schedule",
        )
    
    event_data = delete_event(
        event_id= event_details.event_id,
        schedule_id= event_details.schedule_id,
        db_session= db_session
    )
    
    if event_data is True:
        return JSONResponse(
            content= {
                "details": "Event Deleted Successfully",
                "status": "Success"
            },
            status_code= status.HTTP_200_OK
        )
    else:
        return JSONResponse(
            content= {
                "details": "Event Deletion Failed",
                "status": "Failure"
            },
            status_code= status.HTTP_404_NOT_FOUND
        )
