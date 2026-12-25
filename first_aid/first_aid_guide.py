# Add entries only after verification and approval by qualified clinicians.
approved_guidance = {}


def get_first_aid_guidance(condition):
    """Retrieve a clinically approved entry; never invent missing guidance."""
    if not isinstance(condition, str) or not condition.strip():
        return {
            "available": False,
            "message": "A valid condition name is required.",
        }

    guidance = approved_guidance.get(" ".join(condition.casefold().split()))
    if guidance is None:
        return {
            "available": False,
            "message": "No approved first-aid guidance is available.",
        }

    return {"available": True, "guidance": guidance}
