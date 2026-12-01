from functools import lru_cache
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore", case_sensitive=False)

    scrapingdog_api_key: str = ""
    scrapingdog_base_url: str = "https://api.scrapingdog.com"
    anthropic_api_key: str = ""          # kept for backwards compatibility
    llm_provider: str = "anthropic"      # "anthropic" or "openai" (any OpenAI-compatible API: Gemini, Groq, OpenRouter, OpenAI)
    llm_api_key: str = ""                # preferred; falls back to ANTHROPIC_API_KEY
    llm_base_url: str = ""               # only for provider=openai
    llm_json_mode: bool = True
    llm_model: str = "claude-sonnet-5-5"
    llm_max_tokens: int = 4000

    @property
    def effective_llm_key(self) -> str:
        return self.llm_api_key or self.anthropic_api_key
    supabase_url: str = ""
    supabase_service_key: str = ""

    default_country: str = "in"
    cache_ttl_hours: int = 72
    max_credits_per_analysis: int = 60
    http_timeout_seconds: float = 45
    scrapingdog_retries: int = 3
    scrapingdog_backoff_seconds: float = 1.0
    scrapingdog_concurrency: int = 3

    credit_cost_search: int = 5
    credit_cost_shopping: int = 10
    credit_cost_news: int = 5
    credit_cost_trends: int = 5
    credit_cost_immersive: int = 5

    tathya_api_key: str = ""
    cors_origins: str = "*"
    rate_limit_per_minute: int = 30
    min_evidence: int = 3
    log_level: str = "INFO"


@lru_cache
def get_settings() -> Settings:
    return Settings()
