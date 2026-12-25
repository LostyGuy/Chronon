from typing import Annotated, Optional

import datetime as dt

from pydantic import BaseModel, EmailStr, StringConstraints, PositiveInt

class EventCreationSchema(BaseModel):
    schedule_id: PositiveInt
    title: Annotated[
        str,
        StringConstraints(
            min_length= 1,
            max_length= 255,
            
        )
    ]
    description: Annotated[
        str,
        StringConstraints(
            min_length= 1,
            max_length= 255
        )
    ]
    start_at: dt.datetime
    end_at: dt.datetime
    color_id: PositiveInt
    is_repeating: bool
    repeat_pattern: Annotated[
        str,
        StringConstraints(
            min_length= 1,
            max_length= 255
        )
    ]
    created_by: Optional[PositiveInt] = None
    
class EventDetailsSchema(BaseModel):
    schedule_id: PositiveInt
    event_id: PositiveInt
    
class EventUpdateSchema(BaseModel):
    event_id: PositiveInt
    schedule_id: PositiveInt
    title: Optional[Annotated[
        str,
        StringConstraints(
            min_length= 1,
            max_length= 255,
            
        )
    ]] = None
    description: Optional[Annotated[
        str,
        StringConstraints(
            min_length= 1,
            max_length= 255
        )
    ]] = None
    start_at: Optional[dt.datetime] = None
    end_at: Optional[dt.datetime] = None
    color_id: Optional[PositiveInt] = None
    is_repeating: Optional[bool] = None
    repeat_pattern: Optional[Annotated[
        str,
        StringConstraints(
            min_length= 1,
            max_length= 255
        )
    ]] = None
