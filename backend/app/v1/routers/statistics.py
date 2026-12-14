from fastapi import APIRouter, Depends, Request
from fastapi.responses import JSONResponse
from sqlalchemy.orm import Session

from backend.app.v1.services.utils.tester_count import get_tester_count
from backend.connection.v1.connection import get_db

router = APIRouter()

@router.get("/testers_count", response_class= JSONResponse)
async def testers_count(db_session: Session = Depends(get_db)) -> JSONResponse:
    
    count = get_tester_count(db_session= db_session)
    
    return JSONResponse(
        content= {
            "count": count
        },
        status_code= 200
    )