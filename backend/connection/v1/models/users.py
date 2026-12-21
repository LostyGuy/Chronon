from sqlalchemy import Column, BigInteger, String, Boolean, DateTime, ForeignKey, text, func
from sqlalchemy.orm import Mapped, mapped_column

from backend.connection.v1.connection import Base

class User(Base):
    __tablename__ = 'users'
    user_id: Mapped[int] = mapped_column(
        BigInteger,
        primary_key= True,
        nullable= False,
        autoincrement= True,
    )
    username: Mapped[str] = mapped_column(
        String,
        nullable= False,
    )
    name: Mapped[str] = mapped_column(
        String,
        nullable= False,
    )
    surname: Mapped[str] = mapped_column(
        String,
        nullable= False,
    )
    email: Mapped[str] = mapped_column(
        String,
        nullable= False,
        unique= True,
    )
    hashed_password: Mapped[str] = mapped_column(
        String,
        nullable= False,
    )
    role_id: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey("roles.role_id"),
        nullable= False,
        server_default= text("2"),
    )
    is_active: Mapped[bool] = mapped_column(
        Boolean,
        nullable= False,
        server_default= text("true"),
    )
    last_active: Mapped[DateTime] = mapped_column(
        DateTime(timezone= True),
        nullable= True,
    )
    created_at: Mapped[DateTime] = mapped_column(
        DateTime(timezone= True),
        nullable= False,
        server_default= func.now(),
    )
    policy_agreement: Mapped[bool] = mapped_column(
        Boolean,
        nullable= False,
    )