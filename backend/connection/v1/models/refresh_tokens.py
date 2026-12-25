from sqlalchemy import Column, BigInteger, String, DateTime, Boolean, ForeignKey, func, JSON, text
from sqlalchemy.orm import mapped_column, Mapped

from backend.connection.v1.connection import Base


class RefreshToken(Base):
    __tablename__ = 'refresh_tokens'
    refresh_token_id: Mapped[int] = mapped_column(
        "user_session_id",
        BigInteger,
        primary_key= True,
        nullable= False,
        autoincrement= True,
    )
    user_id: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey("users.user_id"),
        nullable= False,
    )
    token_hash: Mapped[str] = mapped_column(
        String,
        nullable= False,
    )
    expire_at: Mapped[DateTime] = mapped_column(
        DateTime(timezone= True),
        nullable= False,
    )
    is_revoked: Mapped[bool] = mapped_column(
        Boolean,
        nullable= False,
        server_default= text("false"),
    )
    is_active: Mapped[bool] = mapped_column(
        Boolean,
        nullable= False,
        server_default= text("false"),
    )
    device_name: Mapped[str] = mapped_column(
        String,
        nullable= True,
        server_default= text("''"),
    )
    ip_address: Mapped[str] = mapped_column(
        String,
        nullable= False,
    )
    last_used_at : Mapped[DateTime] = mapped_column(
        DateTime(timezone= True),
        nullable= False,
        server_default= func.now(),
    )
    created_at: Mapped[DateTime] = mapped_column(
        DateTime(timezone= True),
        nullable= False,
        server_default= func.now(),
    )
