import time
from collections import defaultdict, deque


class SlidingWindowLimiter:
    """Small in-memory per-client limiter (single process). Use Redis/gateway for multi-worker deployments."""

    def __init__(self, limit_per_minute: int):
        self.limit = limit_per_minute
        self.hits: dict[str, deque] = defaultdict(deque)

    def allow(self, key: str) -> bool:
        if self.limit <= 0:
            return True
        now = time.monotonic()
        q = self.hits[key]
        while q and now - q[0] > 60:
            q.popleft()
        if len(q) >= self.limit:
            return False
        q.append(now)
        return True
