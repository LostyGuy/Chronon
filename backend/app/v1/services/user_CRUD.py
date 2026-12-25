import backend.connection.v1.models as models
from backend.logging import current_function, log_error
from backend.timestamps import current_time
from backend.security.v1.hashing import hash_password

def user_register(name: str, surname: str, username: str, email: str, password: str, db_session, policy_agreement: bool = False) -> bool:
    """
    Registers a new user in the database if the policy agreement is accepted.
    
    Returns:
        True if the user is successfully registered, False if the policy agreement is not accepted or registration fails.
    """
    if policy_agreement:
        new_user = models.User(
            username = username,
            name = name,
            surname = surname,
            email = email,
            hashed_password = hash_password(password),
            role_id = 2,
            policy_agreement = policy_agreement,
            is_active = True,
        )
        db_session.add(new_user)
        db_session.commit()

        return True
    else:
        return False
    
def get_user_profile():
    raise NotImplementedError

def delete_user():
    raise NotImplementedError