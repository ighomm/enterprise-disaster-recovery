"""
Unit Testing Suite for Enterprise Disaster Recovery
Student: Omm | Roll No: 2301730333
"""
import pytest

def validate_selector_environment(selector: dict) -> bool:
    """Verifies that the service selector strictly maps to a valid environment."""
    valid_envs = {"recovery-blue", "recovery-green"}
    return selector.get("app") in valid_envs

def calculate_rto(start_epoch: float, end_epoch: float) -> float:
    """Calculates recovery duration in seconds."""
    if end_epoch < start_epoch:
        raise ValueError("End time cannot precede start time.")
    return end_epoch - start_epoch

def test_selector_valid_environments():
    assert validate_selector_environment({"app": "recovery-green"}) is True
    assert validate_selector_environment({"app": "recovery-blue"}) is True

def test_selector_invalid_environment():
    assert validate_selector_environment({"app": "recovery-red"}) is False
    assert validate_selector_environment({}) is False

def test_rto_calculation_valid():
    duration = calculate_rto(100.0, 185.5)
    assert duration == 85.5

def test_rto_calculation_invalid():
    with pytest.raises(ValueError):
        calculate_rto(200.0, 150.0)
