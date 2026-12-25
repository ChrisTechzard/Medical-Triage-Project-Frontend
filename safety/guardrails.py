def check_safety(
    response,
    emergency_detected=False,
    diagnosis_claimed=False,
    unapproved_medication_advice=False,
):
    """
    Apply explicit safety gates to a response.

    The boolean flags must be supplied by trusted application logic. This
    function is not an NLP classifier and cannot independently detect every
    diagnosis or medication recommendation in arbitrary text.
    """
    if emergency_detected:
        return {
            "approved": False,
            "message": "Emergency warning detected. Escalate immediately.",
        }

    if diagnosis_claimed or unapproved_medication_advice:
        return {
            "approved": False,
            "message": "Response rejected because it violates safety rules.",
        }

    if not isinstance(response, str) or not response.strip():
        return {
            "approved": False,
            "message": "Empty or invalid response rejected.",
        }

    return {"approved": True, "response": response.strip()}
