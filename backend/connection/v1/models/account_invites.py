import datetime as dt

from sqlalchemy import Column, DateTime, String
from sqlalchemy.orm import mapped_column, Mapped

from backend.connection.v1.connection import Base


class AccountInvite(Base):
    __tablename__ = "account_invites"

    email: Mapped[str] = mapped_column(
        String, 
        primary_key= True
    )
    
    token_hash: Mapped[str] = mapped_column(
        String, 
        nullable= False, 
        unique= True
    )
    
    expires_at: Mapped[dt.datetime] = mapped_column(
        DateTime(timezone= True), 
        nullable= False
    )
    
    used_at: Mapped[dt.datetime] = mapped_column(
        DateTime(timezone= True), 
        nullable= True
    )
