from triage.gp_routing import determine_care_pathway


def test_emergency_routing_overrides_other_inputs():
    result = determine_care_pathway(True, False, False)
    assert result["priority"] == "emergency"


def test_urgent_routing_requires_explicit_assessment():
    assert determine_care_pathway(False, True)["priority"] == "urgent"


def test_gp_routing_requires_explicit_assessment():
    assert determine_care_pathway(False, False)["priority"] == "gp"


def test_unknown_urgency_does_not_default_to_gp():
    assert determine_care_pathway(False)["priority"] == "assessment_required"


def test_incomplete_assessment_requires_review():
    assert determine_care_pathway(False, False, False)["priority"] == "assessment_required"
