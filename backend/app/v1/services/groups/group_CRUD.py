from sqlalchemy import select
from sqlalchemy.orm import Session
from uuid import uuid4

import backend.app.v1.services as services
import backend.connection.v1.models as models

def create_group(name: str, created_by: int, db_session: Session, commit: bool = True) -> str:

    uuid: str = str(uuid4())
    new_group = models.Group(
        name = name,
        unique_uuid = uuid,
        created_by = created_by,
    )
    db_session.add(new_group)
    db_session.commit() if commit else db_session.flush()
    
    return uuid