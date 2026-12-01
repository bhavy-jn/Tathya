import pytest

from app.utils.product_matching import match_product


def test_exact_product_match():
    result = match_product(
        "Airdopes 141",
        "boAt",
        "boAt Airdopes 141 offers impressive battery life."
    )

    assert result.classification == "exact"
    assert result.score >= 0.85


def test_different_model_number():
    result = match_product(
        "Airdopes 141",
        "boAt",
        "boAt Airdopes 148 has excellent sound quality."
    )

    assert result.classification == "related"
    assert result.score < 0.85


def test_same_brand_different_product():
    result = match_product(
        "Airdopes 141",
        "boAt",
        "boAt Rockerz wireless headphones review."
    )

    assert result.classification == "related"


def test_unrelated_brand():
    result = match_product(
        "Airdopes 141",
        "boAt",
        "Samsung Galaxy Buds have excellent sound quality."
    )

    assert result.classification == "unrelated"
    assert result.score == 0.0


def test_punctuation_variations():
    result = match_product(
        "Airdopes-141",
        "boAt",
        "boAt Airdopes 141: battery and sound review."
    )

    assert result.classification == "exact"


def test_missing_model_information():
    result = match_product(
        "Airdopes 141",
        "boAt",
        "boAt wireless earbuds have good battery life."
    )

    assert result.classification == "related"


def test_product_without_model_number():
    result = match_product(
        "Acme PowerBank",
        "Acme",
        "Acme PowerBank offers fast charging."
    )

    assert result.classification == "exact"


def test_unrelated_product_without_model_number():
    result = match_product(
        "Acme PowerBank",
        "Acme",
        "Samsung Galaxy smartphone review."
    )

    assert result.classification == "unrelated"