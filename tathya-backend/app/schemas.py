from typing import Literal
from pydantic import BaseModel, Field, field_validator


def _strip(v: str | None):
    return v.strip() if isinstance(v, str) else v


class _Base(BaseModel):
    country: str | None = Field(None, min_length=2, max_length=2, description="ISO country code, e.g. 'in'")
    force_refresh: bool = Field(False, description="Bypass the cache (costs credits)")

    @field_validator("country")
    @classmethod
    def _cc(cls, v):
        return v.lower() if v else v


class TransparencyRequest(_Base):
    product: str = Field(..., min_length=2, max_length=150)
    brand: str | None = Field(None, max_length=80)
    claims: list[str] | None = Field(None, max_length=10, description="Brand claims to test; if omitted they are extracted from official sources")
    official_url: str | None = Field(None, max_length=300)
    include_news: bool = False

    _s = field_validator("product", "brand", mode="before")(_strip)

    @field_validator("claims")
    @classmethod
    def _claims(cls, v):
        if v is None:
            return v
        out = [c.strip() for c in v if c and c.strip()]
        if any(len(c) > 300 for c in out):
            raise ValueError("each claim must be <= 300 characters")
        return out or None


class CompareRequest(_Base):
    product_a: str = Field(..., min_length=2, max_length=150)
    product_b: str | None = Field(None, max_length=150, description="Omit to auto-discover a similar product")
    discover_similar: bool = True

    _s = field_validator("product_a", "product_b", mode="before")(_strip)


class DemandRequest(_Base):
    topic: str = Field(..., min_length=2, max_length=120, description="Product category or problem space")
    location: str | None = Field(None, max_length=80, description="City/region for local demand signals")
    include_trends: bool = True
    include_news: bool = False

    _s = field_validator("topic", "location", mode="before")(_strip)


class AdsRequest(BaseModel):
    analysis_id: str = Field(..., min_length=6, max_length=40, description="id of a saved transparency/comparison/demand analysis")
    persona: Literal["customer", "entrepreneur", "business"]
    goal: str | None = Field(None, max_length=200, description="e.g. 'drive trial signups'")
    channels: list[Literal["google_search", "instagram", "facebook", "youtube", "linkedin", "whatsapp", "display"]] = \
        Field(["google_search", "instagram"], min_length=1, max_length=4)
    language: Literal["en", "hi", "hinglish"] = "en"
    count: int = Field(3, ge=1, le=6)


class Meta(BaseModel):
    analysis_id: str | None = None
    credits_used: int = 0
    api_calls: int = 0
    cache_hits: int = 0
    duration_ms: int = 0
    warnings: list[str] = []


class ApiResponse(BaseModel):
    success: bool
    data: dict | list | None = None
    meta: dict | None = None
    error: dict | None = None
