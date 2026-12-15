#!/usr/bin/env python3
"""Download the four original infographic PNG files already hosted at concordcnc.com,
check their signatures, and embed them in the existing GitHub Pages article.
No Telegraph access or other provider is involved.
"""
from pathlib import Path
import re
import urllib.request

ROOT = Path("docs/articles/one-second-two-prices")
ARTICLE = ROOT / "index.html"
IMAGES = ROOT / "assets"
BASE = "https://concordcnc.com/images/post/1"
ALTS = [
    "One second, two prices: Concord founder's $10 purchase and next-block atomic arbitrage.",
    "Inside the arbitrage transaction: flash loan, buy CNC through Concord, sell on PancakeSwap, repay.",
    "Price convergence in real time, before the purchase, after the purchase and after arbitrage.",
    "Why this event matters: increased internal reserves, newly minted CNC and two-price interaction.",
]
def download(index):
    url = f"{BASE}/{index}.png"
    request = urllib.request.Request(url, headers={
        "User-Agent": "Mozilla/5.0 (compatible; ConcordCNC-GitHub-Pages/1.0)",
        "Accept": "image/png,image/*",
    })
    with urllib.request.urlopen(request, timeout=30) as resp:
        body = resp.read(12_000_001)
        print(f"Image {index}: HTTP {resp.status}; type={resp.headers.get('Content-Type')}; size={len(body)}")
    if len(body) > 12_000_000 or len(body) < 2000 or not body.startswith(b"\x89PNG\r\n\x1a\n"):
        raise ValueError(f"{url} did not return a valid PNG image")
    return body

def main():
    downloaded = [download(i) for i in range(1, 5)]
    old = ARTICLE.read_text(encoding="utf-8")
    figures = list(re.finditer(r'<figure class="visual"[^>]*>[\s\S]*?</figure>', old))
    if len(figures) != 4:
        raise RuntimeError(f"Expected 4 original infographics, found {len(figures)}. Leaving article unchanged.")
    IMAGES.mkdir(parents=True, exist_ok=True)
    for i, body in enumerate(downloaded, 1):
        (IMAGES / f"{i}.png").write_bytes(body)
    replacements = []
    for i, match in enumerate(figures, 1):
        image = f'<figure class="image-figure"><img src="assets/{i}.png" alt="{ALTS[i-1]}" loading="lazy" decoding="async"></figure>'
        replacements.append((match.start(), match.end(), image))
    for start, end, content in reversed(replacements):
        old = old[:start] + content + old[end:]
    stylesheet = '.image-figure{display:block;margin:45px auto 60px;max-width:855px}.image-figure img{display:block;width:100%;height:auto;border-radius:17px;border:1px solid #35535d;box-shadow:0 25px 55px #0007}@media(max-width:620px){.image-figure{margin:37px -7px 45px}.image-figure img{border-radius:11px}}'
    old = old.replace("</style>", stylesheet + "</style>", 1)
    ARTICLE.write_text(old, encoding="utf-8")
    print("All 4 original infographic images are now embedded, in their intended article positions.")
if __name__ == "__main__":
    main()
