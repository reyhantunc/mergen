"""TEST ONLY: serve release build with explicitly fictional example.com news.

Never use this server in production. Run: python3 test/browser_smoke_server.py
"""
import json
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlsplit

ROOT = Path(__file__).resolve().parents[1]
CATEGORIES = [
    {"slug": slug, "name": name}
    for slug, name in [
        ("gundem", "Gündem"), ("spor", "Spor"), ("magazin", "Magazin"),
        ("teknoloji", "Teknoloji"), ("saglik", "Sağlık"),
        ("yazilim", "Yazılım"), ("siber-guvenlik", "Siber Güvenlik"),
    ]
]
FICTIONAL = {
    "id": "00000000-0000-4000-8000-000000000001",
    "title": "Kurgusal test haberi — üretim içeriği değildir",
    "summary": "Bu açıkça kurgusal example.com haberi yalnızca browser smoke testi içindir. Gerçek bir olay veya güvenlik duyurusu değildir.",
    "url": "https://example.com/fictional",
    "sourceName": "Kurgusal Test Kaynağı",
    "categorySlug": "siber-guvenlik", "categoryName": "Siber Güvenlik",
    "publishedAt": "2026-10-23T09:00:00Z", "ingestedAt": "2026-10-23T09:01:00Z",
    "cveId": None,
}


class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(ROOT / "build/web"), **kwargs)

    def do_GET(self):
        url = urlsplit(self.path)
        if url.path == "/api/categories":
            data = CATEGORIES
        elif url.path == "/api/articles":
            query = parse_qs(url.query)
            category = query.get("category", [None])[0]
            search = query.get("q", [""])[0]
            page = int(query.get("page", ["1"])[0])
            matches = (category in (None, FICTIONAL["categorySlug"]) and
                       search.casefold() in FICTIONAL["title"].casefold())
            data = {"items": [FICTIONAL] if matches and page == 1 else [],
                    "total": int(matches), "page": page,
                    "pageSize": int(query.get("pageSize", ["20"])[0])}
        else:
            return super().do_GET()
        payload = json.dumps(data, ensure_ascii=False).encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)


if __name__ == "__main__":
    ThreadingHTTPServer(("127.0.0.1", 8767), Handler).serve_forever()
