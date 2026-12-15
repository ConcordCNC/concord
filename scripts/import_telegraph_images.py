#!/usr/bin/env python3
"""Import the four public Concord infographic links used in the original Telegraph article.
Fails safely without changing the existing illustrated HTML when the source is inaccessible.
Runs once in GitHub Actions; uses public URLs, no tokens or credentials for Telegraph.
"""
import html
import json
import re
import sys
import urllib.parse
import urllib.request
from pathlib import Path

PAGE_PATH = "One-Second-Two-Prices-Concords-Arbitrage-Mechanism-in-Action-12-15"
ARTICLE = Path("docs/articles/one-second-two-prices/index.html")
ASSETS = ARTICLE.parent / "assets"
ALTS = [
    "One second, two prices: founder CNC purchase and atomic arbitrage one second later.",
    "Inside the atomic arbitrage transaction: flash loan, buy through Concord, sell, repay.",
    "Real-time price convergence: external price and internal gap before and after the arbitrage.",
    "Why the event matters for Concord: reserve increase, new issuance, internal rate increase.",
]
PATTERN = re.compile(r'<figure class="visual"[^>]*>.*?</figure>', re.S | re.I)
URL_RE = re.compile(r'https?://[^\s"<>]+?\.(?:png|jpe?g|webp)(?:\?[^\s"<>]*)?', re.I)
USER_AGENT = "Mozilla/5.0 (compatible; ConcordResearchImageImport/1.0; +https://concordcnc.com)"

def get_bytes(url):
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT, "Accept": "text/html,image/*,application/json,*/*"})
    with urllib.request.urlopen(req, timeout=20) as res:
        data = res.read(12_000_000)
        if len(data) >= 12_000_000:
            raise RuntimeError("Too many bytes from source")
        return data

def flatten_nodes(nodes):
    out = []
    def walk(v):
        if isinstance(v, dict):
            attrs = v.get("attrs", {})
            if isinstance(attrs, dict):
                for key in ("href", "src"):
                    if attrs.get(key):
                        out.append(attrs[key])
            for value in v.values():
                walk(value)
        elif isinstance(v, list):
            for value in v:
                walk(value)
        elif isinstance(v, str):
            out.extend(URL_RE.findall(v))
    walk(nodes)
    return out

def candidate_urls():
    links = []
    api_url = "https://api.telegra.ph/getPage/" + PAGE_PATH + "?return_content=true"
    page_url = "https://telegra.ph/" + PAGE_PATH
    for url, mode in ((api_url, "api"), (page_url, "page")):
        try:
            raw = get_bytes(url).decode("utf-8", "replace")
            print("Fetched", mode, "characters:", len(raw))
            snippets = re.findall(r"https?://[^\\s\\\"<>]{2,240}", html.unescape(raw), re.I)
            print("Public URL samples", mode, [x[:180] for x in snippets[:30]])
            if mode == "api":
                obj = json.loads(raw)
                if obj.get("ok"):
                    links.extend(flatten_nodes(obj["result"].get("content", [])))
            else:
                links.extend(URL_RE.findall(html.unescape(raw)))
                # Also inspect regular hyperlink destinations when extensions are hidden by query strings.
                links.extend(re.findall(r'(?:href|src)=["\'](https?://[^"\']+)["\']', html.unescape(raw), re.I))
        except Exception as exc:
            print("Could not read", mode, "source:", str(exc)[:180])
    seen, result = set(), []
    for value in links:
        value = html.unescape(str(value)).strip()
        parsed = urllib.parse.urlsplit(value)
        host = (parsed.hostname or "").lower()
        path = parsed.path.lower()
        if parsed.scheme != "https":
            continue
        if host not in ("concordcnc.com", "www.concordcnc.com", "i.postimg.cc", "telegra.ph", "images.weserv.nl"):
            continue
        if not path.endswith((".png", ".jpg", ".jpeg", ".webp")):
            continue
        if value not in seen:
            seen.add(value)
            result.append(value)
    return result

def image_extension(data):
    if data.startswith(b"\x89PNG\r\n\x1a\n"): return "png"
    if data.startswith(b"\xff\xd8\xff"): return "jpg"
    if len(data) >= 12 and data[:4] == b"RIFF" and data[8:12] == b"WEBP": return "webp"
    raise ValueError("Source returned HTML or an unsupported file instead of an image")

def main():
    urls = candidate_urls()
    print("Found verified candidate direct image URL(s):", len(urls))
    for url in urls:
        print("  ", url[:300])
    if len(urls) < 4:
        print("Original images were not found in Telegraph; existing illustrated HTML remains unchanged.")
        return 0
    chosen = urls[:4]
    downloaded = []
    for i, url in enumerate(chosen, start=1):
        try:
            data = get_bytes(url)
            ext = image_extension(data)
            downloaded.append((i, ext, data))
            print("Downloaded image", i, len(data), "bytes")
        except Exception as exc:
            print("Unable to download image", i, str(exc)[:250])
            print("Aborting safely; no article changes.")
            return 0
    original = ARTICLE.read_text(encoding="utf-8")
    figures = PATTERN.findall(original)
    if len(figures) != 4:
        raise RuntimeError("Expected 4 figures, found " + str(len(figures)) + ". Not changing the article.")
    ASSETS.mkdir(parents=True, exist_ok=True)
    for i, ext, data in downloaded:
        (ASSETS / f"{i:02d}.{ext}").write_bytes(data)
    index = [0]
    def repl(match):
        i = index[0]
        index[0] += 1
        _, ext, _ = downloaded[i]
        alt = html.escape(ALTS[i], quote=True)
        return f'<figure class="visual image-figure"><img src="assets/{i+1:02d}.{ext}" alt="{alt}" loading="lazy" decoding="async"></figure>'
    updated = PATTERN.sub(repl, original)
    updated = updated.replace("</style>", ".image-figure{padding:0!important;background:none!important;border:0!important;overflow:hidden}.image-figure:before{display:none}.image-figure img{display:block;width:100%;height:auto;border-radius:16px}</style>", 1)
    ARTICLE.write_text(updated, encoding="utf-8")
    print("Imported all four original images, in article order.")
    return 0

if __name__ == "__main__":
    sys.exit(main())
