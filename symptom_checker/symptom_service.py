def process_symptoms(symptoms, duration=None, severity=None):
    """
    Normalize and organize patient-provided symptom information.

    This function does not diagnose, grade clinical severity, or determine
    whether a patient is safe.
    """
    if not isinstance(symptoms, (list, tuple)):
        raise ValueError("symptoms must be a list of text descriptions")

    cleaned_symptoms = []
    for symptom in symptoms:
        if not isinstance(symptom, str):
            raise ValueError("each symptom must be text")
        cleaned = " ".join(symptom.strip().split())
        if cleaned:
            cleaned_symptoms.append(cleaned)

    return {
        "symptoms": cleaned_symptoms,
        "duration": duration.strip() if isinstance(duration, str) and duration.strip() else None,
        "severity": severity.strip() if isinstance(severity, str) and severity.strip() else None,
        "assessment_complete": bool(cleaned_symptoms),
    }
