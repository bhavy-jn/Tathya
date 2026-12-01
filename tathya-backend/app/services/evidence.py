"""Turns raw Scrapingdog responses into traceable evidence items (id, url, text, kind)."""

from datetime import datetime, timezone
from urllib.parse import parse_qs, urlparse

from ..utils.text import clean, digest, domain, tokens

_SKIP_PATH = (
    "image", "thumbnail", "link", "token", "url", "id",
    "position", "serpapi", "scrapingdog"
)


class EvidenceStore:
    def __init__(self):
        self.items: list[dict] = []
        self._seen: set[str] = set()

    # -- core -------------------------------------------------------------
    def add(
        self, kind, url, title, text,
        publisher=None, origin=None, tag=None, extra=None
    ):
        text = clean(text)

        if len(text) < 15:
            return None

        key = digest(url, text[:200])

        if key in self._seen:
            existing = next(
                (item for item in self.items if item["digest"] == key),
                None
            )

            if existing:
                if tag == "feedback":
                    existing["tag"] = "feedback"

                if origin and existing.get("origin") != origin:
                    existing["origin"] = f"{existing.get('origin')},{origin}"

            return None

        self._seen.add(key)

        ev = {
            "id": f"E{len(self.items) + 1}",
            "kind": kind,
            "tag": tag,
            "source_url": url or "",
            "publisher": publisher or domain(url),
            "title": clean(title, 200),
            "text": text,
            "origin": origin,
            "digest": key,
            "fetched_at": datetime.now(timezone.utc).isoformat()
        }

        if extra:
            ev["extra"] = extra

        self.items.append(ev)
        return ev

    def by_id(self) -> dict:
        return {e["id"]: e for e in self.items}

    def count(self, **match) -> int:
        return sum(
            1 for e in self.items
            if all(e.get(k) == v for k, v in match.items())
        )

    def public(self, ids=None) -> list[dict]:
        keep = None if ids is None else set(ids)

        return [
            {k: v for k, v in e.items() if k != "digest"}
            for e in self.items
            if keep is None or e["id"] in keep
        ]

    def for_llm(self, only_kinds=None) -> list[dict]:
        return [
            {
                "id": e["id"],
                "kind": e["kind"],
                "tag": e["tag"],
                "publisher": e["publisher"],
                "title": e["title"],
                "text": e["text"]
            }
            for e in self.items
            if only_kinds is None or e["kind"] in only_kinds
        ]

    # -- ingest -----------------------------------------------------------
    def ingest_search(
        self, resp: dict, tag: str,
        official_tokens: set[str] | None = None,
        limit=10
    ) -> int:
        n = 0

        for it in (
            resp.get("organic_results")
            or resp.get("organic_data")
            or []
        )[:limit]:

            url = it.get("link") or it.get("url") or ""
            host = domain(url)

            official = (
                bool(official_tokens)
                and any(t in host for t in official_tokens if len(t) > 2)
            )

            ev = self.add(
                "official" if official else "web",
                url,
                it.get("title"),
                f"{it.get('title', '')}. "
                f"{it.get('snippet') or it.get('description') or ''}",
                origin="google_search",
                tag=tag
            )

            n += bool(ev)

        return n

    def ingest_news(self, resp: dict, tag: str = "news", limit=8) -> int:
        n = 0

        for it in (resp.get("news_results") or [])[:limit]:
            src = it.get("source")
            src = src.get("name") if isinstance(src, dict) else src

            ev = self.add(
                "news",
                it.get("link") or it.get("url"),
                it.get("title"),
                f"{it.get('title', '')}. {it.get('snippet') or ''}",
                publisher=src,
                origin="google_news",
                tag=tag
            )

            n += bool(ev)

        return n

    def ingest_shopping(
        self, resp: dict, tag: str = "listing", limit=5
    ) -> list[dict]:
        """Adds one listing evidence per product; returns structured listings."""
        out = []

        for it in (resp.get("shopping_results") or [])[:limit]:
            url = it.get("product_link") or it.get("link") or ""

            parts = [
                it.get("title", ""),
                f"sold by {it['source']}" if it.get("source") else "",
                f"price {it['price']}" if it.get("price") else "",
                f"rating {it['rating']}" if it.get("rating") else "",
                f"{it['reviews']} reviews" if it.get("reviews") else ""
            ]

            facts = {
                "price": it.get("price"),
                "extracted_price": it.get("extracted_price"),
                "rating": it.get("rating"),
                "reviews": it.get("reviews"),
                "seller": it.get("source"),
                "product_id": it.get("product_id"),
                "page_token": _page_token(it)
            }

            ev = self.add(
                "listing",
                url,
                it.get("title"),
                "; ".join(p for p in parts if p),
                publisher=it.get("source"),
                origin="google_shopping",
                tag=tag,
                extra=facts
            )

            out.append({
                "title": it.get("title", ""),
                "url": url,
                "evidence_id": ev["id"] if ev else None,
                **facts
            })

        return out

    def ingest_immersive(self, resp: dict, url: str, tag: str) -> int:
        """Best-effort: pulls review-like and spec-like text out of the immersive product panel."""
        found: list[tuple[str, str]] = []
        _walk(resp, [], found)

        n = 0

        for kind, text in found[:40]:
            n += bool(
                self.add(
                    kind,
                    url,
                    None,
                    text,
                    origin="google_immersive_product",
                    tag=tag
                )
            )

        return n


def _page_token(it: dict):
    tok = (
        it.get("immersive_product_page_token")
        or it.get("page_token")
    )

    if tok:
        return tok

    link = it.get("scrapingdog_immersive_product_link")

    if link:
        vals = parse_qs(urlparse(link).query).get("page_token")
        return vals[0] if vals else None

    return None


def _walk(node, path, out):
    if isinstance(node, dict):
        for k, v in node.items():
            _walk(v, path + [str(k).lower()], out)

    elif isinstance(node, list):
        for v in node:
            _walk(v, path, out)

    elif isinstance(node, str) and len(node.strip()) >= 25:
        joined = "/".join(path)

        if any(s in joined for s in _SKIP_PATH):
            return

        if "review" in joined or "insight" in joined:
            out.append(("review", node))

        elif any(
            s in joined
            for s in ("spec", "feature", "about", "description", "detail")
        ):
            out.append(("spec", node))


def official_tokens(
    brand: str | None,
    official_url: str | None
) -> set[str]:
    toks = set(tokens(brand or ""))

    if official_url:
        toks |= {
            t for t in tokens(domain(official_url).split(".")[0])
        }

    return {t for t in toks if len(t) > 2}