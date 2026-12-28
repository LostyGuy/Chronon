import jwt
from sqlalchemy import select
from sqlalchemy.orm import Session
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials


from backend.config import get_environmental_variables
from backend.connection.v1.connection import get_db
import backend.connection.v1.models as models


SECRET_KEY = get_environmental_variables("SECRET_KEY")
ALGORITHM = get_environmental_variables("ALGORITHM")

security = HTTPBearer()


def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(security), db_session: Session = Depends(get_db)) -> models.User:
    try:
        payload = jwt.decode(
            jwt= credentials.credentials,
            key= SECRET_KEY,
            algorithms= [ALGORITHM]
        )
        user_id: int = int(payload.get("sub"))
        if user_id is None:
            raise HTTPException(
                status_code= status.HTTP_401_UNAUTHORIZED,
                detail= "Invalid token"
            )
    except (ValueError, TypeError):
        raise HTTPException(
            status_code= status.HTTP_401_UNAUTHORIZED,
            detail= "Invalid user"
        )
    
    except jwt.ExpiredSignatureError:
        raise HTTPException(
            status_code= status.HTTP_401_UNAUTHORIZED,
            detail= "Token has expired"
        )
    except jwt.InvalidTokenError:
        raise HTTPException(
            status_code= status.HTTP_401_UNAUTHORIZED,
            detail= "Invalid token"
        )
        
    user: models.User = db_session.execute(
        select(
            models.User
        ).where(
            models.User.user_id == user_id
        )
    ).scalar_one_or_none()
    
    if user is None:
        raise HTTPException(
            status_code= status.HTTP_401_UNAUTHORIZED,
            detail="User not found"
        )
        
    return user


def get_current_active_user(current_user: models.User = Depends(get_current_user)) -> models.User:
    
    if not current_user.is_active:
        raise HTTPException(
            status_code= status.HTTP_401_UNAUTHORIZED,
            detail= "User Inactive",
        )
    
    return current_user

def require_role(*allowed_role_id: int):
    def role_checker(
        current_user: models.User = Depends(get_current_active_user),
    ) -> models.User:
        if current_user.role_id not in allowed_role_id:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Insufficient permissions",
            )
        return current_user
    return role_checker

async def require_owner(user: models.User = Depends(get_current_user)) -> models.User:
    if user.role_id != 1:
        raise HTTPException(status_code=403, detail="Forbidden")
    return user