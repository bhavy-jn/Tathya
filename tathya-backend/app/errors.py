class TathyaError(Exception):
    status_code = 500
    code = "internal_error"

    def __init__(self, message: str, code: str | None = None, status_code: int | None = None):
        super().__init__(message)
        self.message = message
        if code:
            self.code = code
        if status_code:
            self.status_code = status_code


class ScrapingdogError(TathyaError):
    status_code = 502
    code = "scrapingdog_error"


class ScrapingdogFatal(ScrapingdogError):
    """Auth / config problems: nothing useful can be collected."""
    code = "scrapingdog_auth"


class BudgetExceeded(TathyaError):
    status_code = 402
    code = "credit_budget_exceeded"


class LLMError(TathyaError):
    status_code = 502
    code = "llm_error"
