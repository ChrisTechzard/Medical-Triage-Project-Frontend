from red_flag_detection.red_flags import check_red_flags


def test_detects_emergency_phrase_inside_sentence():
    result = check_red_flags(["I am having severe chest pain right now"])
    assert result["emergency_detected"] is True
    assert result["status"] == "emergency"


def test_detects_common_breathing_variant():
    assert check_red_flags(["I cannot breathe"])["emergency_detected"] is True


def test_detects_unconscious_variant():
    assert check_red_flags(["The person is unconscious"])["emergency_detected"] is True


def test_negated_phrase_requires_assessment():
    result = check_red_flags(["I have no severe chest pain"])
    assert result["emergency_detected"] is False
    assert result["status"] == "assessment_required"


def test_no_configured_phrase_does_not_rule_out_emergency():
    result = check_red_flags(["mild headache"])
    assert result["status"] == "not_detected"
    assert "does not rule out" in result["message"]


def test_empty_symptoms():
    assert check_red_flags([])["status"] == "incomplete"
