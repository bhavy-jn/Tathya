from dataclasses import dataclass
from .llm import LLMClient
from .scrapingdog import ScrapingdogClient


@dataclass
class Services:
    settings: object
    store: object
    sd: ScrapingdogClient
    llm: LLMClient
