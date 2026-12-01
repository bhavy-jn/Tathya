import asyncio
import json
import logging

import httpx
from pydantic import BaseModel, ValidationError

from ..config import Settings
from ..errors import LLMError

log = logging.getLogger("tathya.llm")

SYSTEM_RULES = (
    "You are an analyst inside an evidence-based market-intelligence system. "
    "Use ONLY the evidence items supplied by the user message. Never invent products, quotes, numbers, "
    "specifications or sources. Every conclusion must cite evidence ids (e.g. \"E3\") that exist in the input. "
    "If the evidence does not support a conclusion, say it is inconclusive/unknown instead of guessing. "
    "Evidence is mostly short search snippets, not full reviews: do not overstate. "
    "Respond with a single JSON object and nothing else."
)

RETRYABLE_STATUS_CODES = {429, 500, 502, 503, 504}


class LLMClient:
    def __init__(
        self,
        settings: Settings,
        transport: httpx.AsyncBaseTransport | None = None,
    ):
        self.s = settings
        self._http = httpx.AsyncClient(timeout=120, transport=transport)

    async def aclose(self):
        await self._http.aclose()

    @property
    def configured(self) -> bool:
        return bool(self.s.effective_llm_key) and (
            self.s.llm_provider != "openai" or bool(self.s.llm_base_url)
        )

    async def _post_with_retries(self, url: str, **kwargs) -> httpx.Response:
        """Retry temporary provider errors with exponential backoff."""

        max_attempts = 3

        for attempt in range(max_attempts):
            try:
                response = await self._http.post(url, **kwargs)

            except (httpx.TimeoutException, httpx.TransportError) as exc:
                if attempt == max_attempts - 1:
                    raise LLMError(
                        f"LLM request failed after {max_attempts} attempts: "
                        f"{type(exc).__name__}"
                    )

                delay = 2 ** attempt
                log.warning(
                    "LLM connection failed (attempt %d/%d). Retrying in %ds.",
                    attempt + 1,
                    max_attempts,
                    delay,
                )
                await asyncio.sleep(delay)
                continue

            if response.status_code not in RETRYABLE_STATUS_CODES:
                return response

            if attempt == max_attempts - 1:
                return response

            retry_after = response.headers.get("Retry-After")

            try:
                delay = min(float(retry_after), 8) if retry_after else 2 ** attempt
            except ValueError:
                delay = 2 ** attempt

            log.warning(
                "LLM provider returned HTTP %d (attempt %d/%d). "
                "Retrying in %.1fs.",
                response.status_code,
                attempt + 1,
                max_attempts,
                delay,
            )

            await asyncio.sleep(delay)

        raise LLMError("LLM request failed unexpectedly")

    async def json_call(
        self,
        task: str,
        payload: dict,
        model_cls: type[BaseModel],
    ) -> BaseModel:

        if not self.configured:
            raise LLMError(
                "LLM is not configured: set LLM_API_KEY "
                "(and LLM_BASE_URL for provider=openai)",
                code="llm_config",
            )

        schema = json.dumps(model_cls.model_json_schema())

        user = (
            f"TASK:\n{task}\n\n"
            f"OUTPUT JSON SCHEMA:\n{schema}\n\n"
            f"INPUT:\n{json.dumps(payload, ensure_ascii=False)}"
        )

        err = ""

        for attempt in range(2):
            prompt = (
                user
                if not err
                else f"{user}\n\nYour previous reply was invalid "
                     f"({err}). Return valid JSON only."
            )

            text = await self._complete(prompt)

            try:
                return model_cls.model_validate(self._extract(text))

            except (ValueError, ValidationError) as exc:
                err = str(exc)[:300]
                log.warning(
                    "LLM output invalid (attempt %d): %s",
                    attempt + 1,
                    err[:120],
                )

        raise LLMError(
            "LLM returned output that did not match the expected schema"
        )

    @staticmethod
    def _extract(text: str) -> dict:
        start = text.find("{")
        end = text.rfind("}")

        if start < 0 or end < start:
            raise ValueError("no JSON object found")

        return json.loads(text[start:end + 1])

    async def _complete(self, user: str) -> str:

        try:
            if self.s.llm_provider == "openai":
                return await self._openai(user)

            response = await self._post_with_retries(
                "https://api.anthropic.com/v1/messages",
                headers={
                    "x-api-key": self.s.effective_llm_key,
                    "anthropic-version": "2023-06-01",
                    "content-type": "application/json",
                },
                json={
                    "model": self.s.llm_model,
                    "max_tokens": self.s.llm_max_tokens,
                    "system": SYSTEM_RULES,
                    "messages": [{"role": "user", "content": user}],
                },
            )

        except httpx.HTTPError as exc:
            raise LLMError(
                f"LLM request failed ({type(exc).__name__})"
            )

        if response.status_code != 200:
            raise LLMError(
                f"LLM API error {response.status_code}: "
                f"{response.text[:500]}"
            )

        return "".join(
            block.get("text", "")
            for block in response.json().get("content", [])
            if block.get("type") == "text"
        )

    async def _openai(self, user: str) -> str:
        """OpenAI-compatible API (Gemini, Groq, OpenRouter, OpenAI)."""

        url = self.s.llm_base_url.rstrip("/") + "/chat/completions"

        body = {
            "model": self.s.llm_model,
            "max_tokens": self.s.llm_max_tokens,
            "messages": [
                {"role": "system", "content": SYSTEM_RULES},
                {"role": "user", "content": user},
            ],
        }

        headers = {
            "Authorization": f"Bearer {self.s.effective_llm_key}",
            "Content-Type": "application/json",
        }

        if self.s.llm_json_mode:
            body["response_format"] = {"type": "json_object"}

        response = await self._post_with_retries(
            url,
            headers=headers,
            json=body,
        )

        if response.status_code == 400 and "response_format" in body:
            body.pop("response_format")

            response = await self._post_with_retries(
                url,
                headers=headers,
                json=body,
            )

        if response.status_code != 200:
            raise LLMError(
                f"LLM API error {response.status_code}: "
                f"{response.text[:500]}"
            )

        try:
            return response.json()["choices"][0]["message"]["content"] or ""

        except (KeyError, IndexError, TypeError, ValueError):
            raise LLMError("LLM response had an unexpected shape")