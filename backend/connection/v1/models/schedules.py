from sqlalchemy import Column, BigInteger, String, DateTime, ForeignKey, Text, func, Boolean
from sqlalchemy.orm import Mapped, mapped_column
import datetime as dt

from backend.connection.v1.connection import Base


class Schedule(Base):
    __tablename__ = 'schedules'
    schedule_id: Mapped[int] = mapped_column(
        BigInteger,
        primary_key= True,
        nullable= False,
        autoincrement= True,
    )
    name: Mapped[str] = mapped_column(
        String,
        nullable= False,
    )
    description: Mapped[str] = mapped_column(
        String,
        nullable= True,
    )
    status: Mapped[str] = mapped_column(
        String,
        nullable= False,
    )
    group_id: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey("groups.group_id"),
        nullable= True,
    )
    created_by: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey("users.user_id"),
        nullable= False,
    )
    created_at: Mapped[dt.datetime] = mapped_column(
        DateTime(timezone= True),
        nullable= False,
        server_default= func.now(),
    )
    updated_at: Mapped[dt.datetime] = mapped_column(
        DateTime(timezone= True),
        nullable= True,
        server_default= func.now(),
    )
