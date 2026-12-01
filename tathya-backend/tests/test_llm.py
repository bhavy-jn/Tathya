import httpx
import pytest
from pydantic import BaseModel

from app.config import Settings
from app.errors import LLMError
from app.services.llm import LLMClient


class Out(BaseModel):
    ok: bool = False


def client(handler, **kw):
    s = Settings(llm_provider="openai", llm_api_key="k", llm_base_url="https://gem.example/v1beta/openai/", llm_model="m", **kw)
    return LLMClient(s, transport=httpx.MockTransport(handler))


async def test_openai_compatible_call_and_json_mode_fallback():
    seen = []

    def h(req):
        body = __import__("json").loads(req.content)
        seen.append((str(req.url), req.headers["authorization"], "response_format" in body))
        if "response_format" in body:
            return httpx.Response(400, json={"error": "unsupported"})
        return httpx.Response(200, json={"choices": [{"message": {"content": "```json\n{\"ok\": true}\n```"}}]})

    out = await client(h).json_call("t", {}, Out)
    assert out.ok is True
    assert seen[0][0] == "https://gem.example/v1beta/openai/chat/completions" and seen[0][1] == "Bearer k"
    assert seen[0][2] is True and seen[1][2] is False


async def test_unconfigured_and_bad_shape():
    c = LLMClient(Settings(
    llm_provider="openai",
    llm_api_key="k",
    llm_base_url=""
)) # no base url
    assert c.configured is False
    with pytest.raises(LLMError):
        await c.json_call("t", {}, Out)
    bad = client(lambda r: httpx.Response(200, json={"nope": 1}))
    with pytest.raises(LLMError):
        await bad.json_call("t", {}, Out)
