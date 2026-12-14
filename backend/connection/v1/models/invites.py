from sqlalchemy import BigInteger, Boolean, Column, DateTime, String, func, ForeignKey

from backend.connection.v1.connection import Base

class Invite(Base):
    __tablename__ = "invites"
    
    invite_id = Column(
        BigInteger,
        primary_key= True,
        nullable= False,
        autoincrement= True
    )
    group_id = Column(
        BigInteger,
        ForeignKey("groups.group_id"),
        nullable= False,
    )
    assigned_role_id = Column(
        BigInteger,
        ForeignKey("roles.role_id"),
        nullable= False
    )
    is_active = Column(
        Boolean,
        nullable= False
    )
    invite_code = Column(
        String,
        nullable= False
    )
    max_uses = Column(
        BigInteger,
        nullable= True,
        default= None
    )
    current_uses = Column(
        BigInteger,
        nullable= True,
        default= 0
    )
    created_by = Column(
        BigInteger,
        ForeignKey("users.user_id"),
        nullable= False
    )
    created_at = Column(
        DateTime(timezone= True),
        nullable= False,
        server_default= func.now()
    )
    expires_at = Column(
        DateTime(timezone= True),
        nullable= False
    )
