from sqlalchemy import Column, BigInteger, String, DateTime, ForeignKey, func
from sqlalchemy.orm import Mapped, mapped_column
import datetime as dt

from backend.connection.v1.connection import Base


class Group(Base):
    __tablename__ = 'groups'
    group_id: Mapped[int] = mapped_column(
        BigInteger,
        primary_key= True,
        nullable= False,
        autoincrement= True,
    )
    name: Mapped[str] = mapped_column(
        String,
        nullable= False,
    )
    unique_uuid: Mapped[str] = mapped_column(
        String,
        nullable= False,
        unique= True,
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


class GroupMember(Base):
    __tablename__ = 'group_members'
    group_member_id: Mapped[int] = mapped_column(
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
    group_id: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey("groups.group_id"),
        nullable= False,
    )
    role_id: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey("roles.role_id"),
        nullable= False,
    )
    joined_at: Mapped[dt.datetime] = mapped_column(
        DateTime(timezone= True),
        nullable= False,
        server_default= func.now(),
    )
    left_at: Mapped[dt.datetime] = mapped_column(
        DateTime(timezone= True),
        nullable= True,
    )
    created_at: Mapped[dt.datetime] = mapped_column(
        DateTime(timezone= True),
        nullable= False,
        server_default= func.now(),
    )