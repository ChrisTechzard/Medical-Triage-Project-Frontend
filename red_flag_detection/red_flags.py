"""
Prototype red-flag matcher.

The phrases below are demonstration examples, not a complete or validated
clinical rule set. A negative match must never be interpreted as proof that
the patient is safe. Obtain clinical review before real-world use.
"""

import re


# Each canonical flag contains common patient-language variants. Keep this
# list limited to signs approved by the clinical team.
EMERGENCY_PHRASES = {
    "severe difficulty breathing": (
        "severe difficulty breathing",
        "difficulty breathing",
        "trouble breathing",
        "shortness of breath",
        "cannot breathe",
        "can't breathe",
        "cannot catch my breath",
    ),
    "unconsciousness": (
        "unconsciousness",
        "unconscious",
        "unresponsive",
        "not conscious",
    ),
    "severe chest pain": (
        "severe chest pain",
        "intense chest pain",
        "crushing chest pain",
        "heavy chest pain",
    ),
}

_NEGATION = re.compile(
    r"\b(no|not|never|without|denies|don't|doesn't|didn't)\b"
    r"(?:\W+\w+){0,4}\W*$",
    re.IGNORECASE,
)


def _normalize(value):
    return " ".join(value.casefold().strip().split())


def _is_negated(text, start):
    # A nearby negation makes the finding ambiguous rather than safely absent.
    prefix = text[max(0, start - 45):start]
    return bool(_NEGATION.search(prefix))


def check_red_flags(symptoms):
    """Check symptom descriptions against configured demonstration phrases."""
    if not symptoms or not any(isinstance(item, str) and item.strip() for item in symptoms):
        return {
            "emergency_detected": False,
            "status": "incomplete",
            "detected_flags": [],
            "message": "No usable symptoms were provided. Assessment cannot proceed.",
        }

    detected_flags = []
    uncertain_flags = []

    for symptom in symptoms:
        if not isinstance(symptom, str):
            continue

        normalized = _normalize(symptom)
        for canonical, phrases in EMERGENCY_PHRASES.items():
            for phrase in phrases:
                match = re.search(r"(?<!\w)" + re.escape(phrase) + r"(?!\w)", normalized)
                if not match:
                    continue
                if _is_negated(normalized, match.start()):
                    uncertain_flags.append(symptom)
                else:
                    detected_flags.append(symptom)
                break

    if detected_flags:
        return {
            "emergency_detected": True,
            "status": "emergency",
            "detected_flags": list(dict.fromkeys(detected_flags)),
            "message": (
                "A configured emergency warning phrase was identified. "
                "Seek immediate emergency medical assessment."
            ),
        }

    if uncertain_flags:
        return {
            "emergency_detected": False,
            "status": "assessment_required",
            "detected_flags": [],
            "uncertain_flags": list(dict.fromkeys(uncertain_flags)),
            "message": (
                "A possible warning phrase appears negated or ambiguous. "
                "Do not treat this automated result as clearance; obtain professional assessment."
            ),
        }

    return {
        "emergency_detected": False,
        "status": "not_detected",
        "detected_flags": [],
        "message": (
            "No configured emergency warning phrase was detected. "
            "This limited prototype cannot rule out an emergency."
        ),
    }
