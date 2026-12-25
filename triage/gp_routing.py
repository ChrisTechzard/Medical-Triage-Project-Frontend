def determine_care_pathway(
    emergency_detected=None,
    urgent_condition=None,
    assessment_complete=True,
):
    """
    Select a preliminary pathway from explicit upstream assessment results.

    urgent_condition must come from a separately implemented, clinically
    approved assessment. None means that urgency has not been established.
    """
    if emergency_detected is True:
        return {
            "priority": "emergency",
            "action": "Seek immediate emergency medical care.",
        }

    if not assessment_complete or emergency_detected is None:
        return {
            "priority": "assessment_required",
            "action": "More information or professional assessment is required.",
        }

    if urgent_condition is True:
        return {
            "priority": "urgent",
            "action": "Arrange prompt medical assessment.",
        }

    if urgent_condition is False:
        return {
            "priority": "gp",
            "action": "Arrange general practitioner assessment.",
        }

    return {
        "priority": "assessment_required",
        "action": (
            "Urgency has not been established by an approved clinical rule. "
            "Obtain professional assessment; do not infer a routine GP pathway."
        ),
    }
