"""SQLAlchemy models registered with Alembic metadata."""

from app.models.consultation import Consultation
from app.models.doctor import Doctor
from app.models.patient import Patient
from app.models.user import User

__all__ = ["User", "Patient", "Doctor", "Consultation"]
