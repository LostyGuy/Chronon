import os

import hmac
import hashlib
import argon2
from argon2 import PasswordHasher
from hashlib import sha256 as algorithm

from backend.config import get_environmental_variables

PEPPER = get_environmental_variables("PASSWORD_PEPPER").encode()
HASH_SALT = get_environmental_variables("HASH_SALT")

ph = PasswordHasher(
    time_cost=3,
    memory_cost=65536,  # 64 MiB
    parallelism=1,
)

def hash_string(input , hash_salt = HASH_SALT) -> str:
    return algorithm((input + hash_salt).encode()).hexdigest()

def _apply_pepper(password: str) -> str:
    return hmac.new(PEPPER, password.encode(), hashlib.sha256).hexdigest()

def hash_password(password: str) -> str:
    return ph.hash(_apply_pepper(password))

def verify_password(stored_hash: str, password: str) -> bool:
    try:
        result = ph.verify(stored_hash, _apply_pepper(password))
        return result
    except argon2.exceptions.VerifyMismatchError:
        return False
    except argon2.exceptions.VerificationError:
        return False
    except argon2.exceptions.InvalidHashError:
        return False
