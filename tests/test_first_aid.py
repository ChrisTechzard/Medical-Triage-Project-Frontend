from first_aid.first_aid_guide import (
    get_first_aid_guidance,
    approved_guidance
)


def test_guidance_not_available():
    result = get_first_aid_guidance("unknown condition")

    assert result["available"] is False


def test_guidance_available(monkeypatch):
    monkeypatch.setitem(
        approved_guidance,
        "test condition",
        "Example of clinically approved guidance"
    )

    result = get_first_aid_guidance("test condition")

    assert result["available"] is True
    assert result["guidance"] == "Example of clinically approved guidance"