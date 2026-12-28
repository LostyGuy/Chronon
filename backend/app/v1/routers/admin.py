from pydantic import BaseModel
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from fastapi import APIRouter, BackgroundTasks, Depends, HTTPException

from backend.connection.v1.connection import get_db
from backend.app.v1.schemas.admin import EmailIn, SendIn
import backend.connection.v1.models as models
from backend.app.v1.services.email_service import send_email
from backend.security.v1.user_access import require_owner

router = APIRouter()

@router.post("/emails/test")
async def send_test(data: EmailIn, owner: models.User = Depends(require_owner)):
    
    await send_email([owner.email], data.subject, data.html)
    return {"sent_to": owner.email}


@router.post("/emails/send", status_code=202)
async def send(
    data: SendIn,
    background: BackgroundTasks,
    db: AsyncSession = Depends(get_db),
):
    
    query = select(models.User.email)
    
    if not data.send_to_all:
        query = query.where(
            models.User.user_id.in_(data.user_ids)
        )
        
    emails = list((
        await db.execute(query)
        ).scalars().all()
    )
    
    if not emails:
        raise HTTPException(status_code=400, detail="No recipients")
    
    background.add_task(send_email, emails, data.subject, data.html)
    return {"recipients": len(emails)}


@router.get("/users")
async def list_users(db: AsyncSession = Depends(get_db)):
    
    result = await db.execute(
        select(
            models.User.user_id, 
            models.User.email
            ).order_by(
                models.User.email
            )
    )
    
    return [
        {
            "id": row.id, 
            "email": row.email
        } for row in result
    ]
