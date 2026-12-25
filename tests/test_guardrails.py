from safety.guardrails import check_safety


def test_approves_non_empty_safe_response():
    assert check_safety("Please describe your symptoms.")["approved"] is True


def test_blocks_emergency_response():
    assert check_safety("Please seek medical attention.", emergency_detected=True)["approved"] is False


def test_blocks_diagnosis():
    assert check_safety("You have malaria.", diagnosis_claimed=True)["approved"] is False


def test_blocks_unapproved_medication_advice():
    assert check_safety("Take this medication.", unapproved_medication_advice=True)["approved"] is False


def test_blocks_empty_and_non_string_responses():
    assert check_safety("")["approved"] is False
    assert check_safety(None)["approved"] is False
