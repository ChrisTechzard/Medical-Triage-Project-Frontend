import pytest
from sqlalchemy import create_engine
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import sessionmaker

from app.database.base import Base
from app.models import Consultation, Doctor, Patient, User


@pytest.fixture()
def db_session():
    engine = create_engine("sqlite:///:memory:")
    Base.metadata.create_all(engine)
    session = sessionmaker(bind=engine)()
    try:
        yield session
    finally:
        session.close()
        engine.dispose()


def test_user_patient_doctor_and_consultation_relationships(db_session):
    patient_user = User(email="patient@example.test", hashed_password="hashed", full_name="Test Patient", role="patient")
    doctor_user = User(email="doctor@example.test", hashed_password="hashed", full_name="Test Doctor", role="doctor")
    db_session.add_all([patient_user, doctor_user])
    db_session.flush()

    patient = Patient(user_id=patient_user.id)
    doctor = Doctor(user_id=doctor_user.id, license_number="LIC-TEST-001", is_verified=True)
    db_session.add_all([patient, doctor])
    db_session.flush()

    consultation = Consultation(patient_id=patient.id, doctor_id=doctor.id, reason="Test consultation")
    db_session.add(consultation)
    db_session.commit()

    saved = db_session.get(Consultation, consultation.id)
    assert saved.patient.user.email == "patient@example.test"
    assert saved.doctor.user.email == "doctor@example.test"
    assert saved.status == "requested"


def test_user_email_must_be_unique(db_session):
    db_session.add_all([
        User(email="same@example.test", hashed_password="one", full_name="One"),
        User(email="same@example.test", hashed_password="two", full_name="Two"),
    ])
    with pytest.raises(IntegrityError):
        db_session.commit()
