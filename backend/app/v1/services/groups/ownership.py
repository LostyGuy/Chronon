from fastapi import HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session

import backend.connection.v1.models as models


def own_group(group_id: str, user: models.User, db_session: Session) -> models.Group:
    """The calendar, but only for the person who created it."""
    group = db_session.execute(
        select(models.Group).where(models.Group.unique_uuid == group_id)
    ).scalar_one_or_none()
    if group is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, detail="Group not found")
    if group.created_by != user.user_id:
        raise HTTPException(
            status.HTTP_403_FORBIDDEN, detail="Only the calendar creator can do this"
        )
    return group
