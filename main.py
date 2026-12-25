import os
from typing import Literal

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, ConfigDict, Field, field_validator

from ai_service.gemini_service import summarize_symptoms
from first_aid.first_aid_guide import get_first_aid_guidance
from red_flag_detection.red_flags import check_red_flags
from safety.guardrails import check_safety
from symptom_checker.symptom_service import process_symptoms
from triage.gp_routing import determine_care_pathway


app = FastAPI(title="AI Triage and Safety Service")

_default_origins = [
    "http://localhost:5500",
    "http://127.0.0.1:5500",
    "http://localhost:3000",
    "http://localhost:5173",
]
_allowed_origins = [
    origin.strip()
    for origin in os.getenv("CORS_ORIGINS", ",".join(_default_origins)).split(",")
    if origin.strip()
]
app.add_middleware(
    CORSMiddleware,
    allow_origins=_allowed_origins,
    allow_credentials=True,
    allow_methods=["GET", "POST", "OPTIONS"],
    allow_headers=["Content-Type", "Authorization"],
)


class PatientRequest(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True)

    age: int = Field(ge=0, le=130)
    age_unit: Literal["days", "months", "years"]
    symptoms: list[str] = Field(min_length=1)
    duration: str | None = Field(default=None, max_length=200)
    severity: str | None = Field(default=None, max_length=100)
    condition: str | None = Field(default=None, max_length=200)

    @field_validator("symptoms")
    @classmethod
    def validate_symptoms(cls, value):
        cleaned = [" ".join(item.split()) for item in value if item.strip()]
        if not cleaned:
            raise ValueError("At least one non-empty symptom description is required.")
        return cleaned


@app.get("/")
def home():
    return {"message": "AI Triage and Safety Service is running."}


@app.post("/triage")
def triage_patient(patient: PatientRequest):
    # Process input and run local warning checks before any external AI call.
    patient_data = process_symptoms(
        symptoms=patient.symptoms,
        duration=patient.duration,
        severity=patient.severity,
    )
    patient_data.update({"age": patient.age, "age_unit": patient.age_unit})

    red_flag_result = check_red_flags(patient_data["symptoms"])
    emergency_detected = red_flag_result["emergency_detected"]

    # Do not call Gemini on the emergency path. Its availability or output
    # must never delay or change emergency escalation.
    if emergency_detected:
        ai_summary = {
            "available": False,
            "message": "AI summarization skipped because an emergency warning phrase was detected.",
        }
    else:
        ai_summary = summarize_symptoms(
            symptoms=patient_data["symptoms"],
            duration=patient_data["duration"],
            severity=patient_data["severity"],
            age=patient.age,
            age_unit=patient.age_unit,
        )

    # No clinically approved urgency classifier exists in this repository yet.
    # Therefore urgent_condition intentionally remains None; do not guess GP
    # versus urgent from the absence of a configured red flag.
    assessment_complete = (
        patient_data["assessment_complete"]
        and red_flag_result["status"] == "not_detected"
    )
    care_pathway = determine_care_pathway(
        emergency_detected=emergency_detected,
        urgent_condition=None,
        assessment_complete=assessment_complete,
    )

    first_aid = (
        get_first_aid_guidance(patient.condition)
        if patient.condition
        else {
            "available": False,
            "message": "No condition was supplied for first-aid lookup.",
        }
    )

    summary_text = (
        ai_summary.get("summary")
        if ai_summary.get("available")
        else "AI summary unavailable. The supplied information has not been clinically assessed."
    )
    safety_result = check_safety(
        response=summary_text,
        emergency_detected=emergency_detected,
    )

    if emergency_detected:
        patient_message = (
            "A configured emergency warning phrase was detected. "
            "Seek immediate emergency medical care now. Do not wait for an AI response."
        )
    elif care_pathway["priority"] == "assessment_required":
        patient_message = (
            "This prototype cannot establish a safe care pathway from the available "
            "information. Please obtain assessment from a qualified healthcare professional."
        )
    else:
        patient_message = care_pathway["action"]

    return {
        "patient_information": patient_data,
        "ai_summary": ai_summary,
        "red_flag_assessment": red_flag_result,
        "care_pathway": care_pathway,
        "first_aid_guidance": first_aid,
        "safety_check": safety_result,
        "patient_message": patient_message,
        "prototype_notice": (
            "This software is a prototype, not a medical device or a substitute "
            "for professional assessment. A negative automated red-flag result "
            "does not rule out an emergency."
        ),
    }
