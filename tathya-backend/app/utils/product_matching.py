"""Product identity matching for evidence relevance validation."""

import re
from dataclasses import dataclass

from .text import tokens


@dataclass(frozen=True)
class ProductMatch:
    classification: str
    score: float
    matched_tokens: tuple[str, ...]
    reason: str


# Network and connectivity terms are not model identifiers.
NETWORK_TERMS = {
    "4g", "5g", "lte", "wifi", "wi-fi"
}

# Storage and memory capacities are optional specifications.
CAPACITY_PATTERN = re.compile(
    r"^\d+(?:\.\d+)?(?:gb|tb|mb|ram)$",
    re.IGNORECASE
)

# Explicit product variants must not be treated as interchangeable.
VARIANT_TERMS = {
    "ultra",
    "plus",
    "fe",
    "pro",
    "max",
    "mini",
    "lite",
    "fold",
    "flip",
    "edge"
}


def _normalize(value: str) -> str:
    return " ".join(tokens(value or ""))


def _model_tokens(value: str) -> set[str]:
    """Extract core model identifiers, excluding capacities and networks."""
    result = set()

    for token in tokens(value or ""):
        token = token.lower()

        if not any(char.isdigit() for char in token):
            continue

        if token in NETWORK_TERMS:
            continue

        if CAPACITY_PATTERN.match(token):
            continue

        result.add(token)

    return result


def _variant_tokens(value: str) -> set[str]:
    """Extract explicit product variant identifiers."""
    words = set(tokens(value or ""))
    return words & VARIANT_TERMS


def match_product(
    target_product: str,
    target_brand: str,
    evidence_text: str,
) -> ProductMatch:

    target = _normalize(target_product)
    evidence = _normalize(evidence_text)
    brand = _normalize(target_brand)

    target_words = set(target.split())
    evidence_words = set(evidence.split())

    target_models = _model_tokens(target_product)
    evidence_models = _model_tokens(evidence_text)

    target_variants = _variant_tokens(target_product)
    evidence_variants = _variant_tokens(evidence_text)

    overlap = target_words & evidence_words

    brand_words = set(brand.split())
    brand_matches = (
        bool(brand_words)
        and brand_words.issubset(evidence_words)
    )

    # Different explicit model identifiers.
    if target_models and evidence_models:
        if target_models.isdisjoint(evidence_models):
            return ProductMatch(
                classification="related" if brand_matches else "unrelated",
                score=0.30 if brand_matches else 0.0,
                matched_tokens=tuple(sorted(overlap)),
                reason=(
                    "Different model identifiers from the same brand."
                    if brand_matches
                    else "Different model identifiers and brand."
                ),
            )

    # A different explicit product variant cannot be an exact match.
    if target_variants != evidence_variants:
        if target_variants or evidence_variants:
            return ProductMatch(
                classification="related" if brand_matches else "unrelated",
                score=0.45 if brand_matches else 0.0,
                matched_tokens=tuple(sorted(overlap)),
                reason="Product variant differs or is not fully verified.",
            )

    # Core model identifiers match.
    if target_models and evidence_models:
        if target_models == evidence_models:
            return ProductMatch(
                classification="exact",
                score=0.95,
                matched_tokens=tuple(sorted(overlap)),
                reason="Core model identifiers match.",
            )

        return ProductMatch(
            classification="related",
            score=0.65,
            matched_tokens=tuple(sorted(overlap)),
            reason="Core model partially matches; identity needs verification.",
        )

    # Target has a model number, but evidence does not.
    if target_models and not evidence_models:
        if brand_matches and len(overlap) >= 2:
            return ProductMatch(
                classification="exact",
                score=0.80,
                matched_tokens=tuple(sorted(overlap)),
                reason="Strong product-name match; model identifier missing.",
            )

        return ProductMatch(
            classification="related" if brand_matches else "unrelated",
            score=0.40 if brand_matches else 0.0,
            matched_tokens=tuple(sorted(overlap)),
            reason="Evidence does not contain the requested model identifier.",
        )

    # Fallback for products without model numbers.
    if not target_models and target_words:
        meaningful_target = target_words - NETWORK_TERMS
        meaningful_evidence = evidence_words - NETWORK_TERMS

        meaningful_overlap = meaningful_target & meaningful_evidence

        ratio = (
            len(meaningful_overlap) / len(meaningful_target)
            if meaningful_target else 0
        )

        if ratio >= 0.80 and len(meaningful_overlap) >= 2:
            return ProductMatch(
                classification="exact",
                score=0.85,
                matched_tokens=tuple(sorted(meaningful_overlap)),
                reason="Strong product-name match.",
            )

    # Same brand but insufficient product identity.
    if brand_matches and overlap:
        return ProductMatch(
            classification="related",
            score=0.45,
            matched_tokens=tuple(sorted(overlap)),
            reason="Brand matches, but exact product identity is unverified.",
        )

    return ProductMatch(
        classification="unrelated",
        score=0.0,
        matched_tokens=tuple(sorted(overlap)),
        reason="Insufficient product identity match.",
    )