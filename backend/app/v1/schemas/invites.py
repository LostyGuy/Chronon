from typing import Annotated

from pydantic import BaseModel, PositiveInt, FutureDatetime

class Invite_Creation(BaseModel):
    group_id: PositiveInt
    max_uses: PositiveInt | None = None
    expires_at: FutureDatetime
    created_by: PositiveInt
    assigned_role_id: PositiveInt = 2