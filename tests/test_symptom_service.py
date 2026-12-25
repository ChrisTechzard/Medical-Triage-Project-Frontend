import pytest
from symptom_checker.symptom_service import process_symptoms


def test_process_symptoms_normalizes_text():
    result = process_symptoms(["  headache ", "dizziness"], " 2 hours ", " moderate ")
    assert result["symptoms"] == ["headache", "dizziness"]
    assert result["duration"] == "2 hours"
    assert result["severity"] == "moderate"
    assert result["assessment_complete"] is True


def test_rejects_non_list_symptoms():
    with pytest.raises(ValueError):
        process_symptoms("headache")


def test_discards_empty_items():
    assert process_symptoms([" ", "headache"])["symptoms"] == ["headache"]
