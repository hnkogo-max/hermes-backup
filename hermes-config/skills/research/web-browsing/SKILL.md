---
name: web-browsing
description: "Browse, scrape, and automate websites — Playwright, Selenium+UC, OCR, anti-captcha, tor. Concise look-and-report workflow, no raw data dumps."
version: 2.0.0
author: Hermes Agent
metadata:
  hermes:
    tags: [browser, playwright, selenium, web, research, browsing, scraping, ocr, captcha]
---

# Web Browsing & Automation

Browse, scrape, and interact with websites using headless browsers, OCR, and anti-detection tools. Navigate, click, read pages, solve captchas, and download media — all from the terminal.

## When to Use

- User says "look at this site", "check out this tool", "go to [URL]"
- Need to evaluate a product, library, or service from its website
- Need to read documentation that isn't available via API
- Scraping data from pages that require JavaScript rendering
- Sites with captchas, bot detection, or anti-scraping measures
- Downloading video/audio from the web

## ⚠️ Core Rule: NO RAW DATA DUMPS

**This is the user's #1 pet peeve.** Never paste raw JSON, curl output, API responses, or unprocessed HTML into the conversation. That garbage fills up context for nothing.

**Correct workflow:**
1. Open the site in browser → read with your eyes (via selectors)
2. Report concisely in human language — what it is, key points
3. Not needed? Say so and forget it. Needed? Install and use it.
4. **One short summary, no walls of text.**

## Tool Selection

| Situation | Tool |
|-----------|------|
| Quick page read, no bot detection | Playwright |
| Bot detection / anti-bot (Cloudflare, etc.) | Selenium + undetected-chromedriver |
| Text captcha (image with letters/numbers) | Selenium → screenshot → Tesseract OCR |
| reCAPTCHA / hCaptcha | 2captcha API ($0.01-0.03/solve) |
| Need anonymity | tor + PySocks proxy |
| Download video/audio | yt-dlp |
| Convert/cut media | ffmpeg |
| Parse HTML without browser | beautifulsoup4 + lxml |
| Parse HTML from terminal | `pup` (like jq for HTML) |
| Parse JSON from terminal | `jq` |
| Rotate user-agent | fake-useragent |
| HTTP requests (no browser needed) | httpx (HTTP/2 support) |

## Playwright Template

```python
from playwright.sync_api import sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(headless=True)
    page = browser.new_page()
    page.goto("https://example.com", timeout=30000)
    
    title = page.title()
    content = page.locator("main, article, .content, #readme").first.text_content(timeout=5000)
    browser.close()
```

## Selenium + Undetected-Chromedriver Template

For sites that detect Playwright or headless Chrome:

```python
import undetected_chromedriver as uc

options = uc.ChromeOptions()
options.add_argument('--headless=new')
options.add_argument('--no-sandbox')
options.add_argument('--disable-dev-shm-usage')

driver = uc.Chrome(options=options, version_main=147)
driver.get("https://example.com")
title = driver.title
driver.quit()
```

## Captcha Solving

### Simple text captcha (Tesseract OCR)
```python
from PIL import Image
import pytesseract

# Screenshot the captcha element
captcha_img = element.screenshot_as_png()
img = Image.open(io.BytesIO(captcha_img))
text = pytesseract.image_to_string(img, lang='eng+rus').strip()
```

### reCAPTCHA / hCaptcha (2captcha)
```python
import twocaptcha
solver = twocaptcha.captcha2captcha.ApiClient2Captcha(api_key='YOUR_KEY')
result = solver.solve_captcha(site_key, page_url)
```

## Tor Proxy Template

```python
import httpx

# Start tor service first: `service tor start`
# Default SOCKS5: 127.0.0.1:9050
client = httpx.Client(proxy="socks5://127.0.0.1:9050")
resp = client.get("https://check.torproject.org/api/ip")
```

## Rules

### DO:
- Use browser (Playwright or Selenium) to visit and read pages
- Give **concise human-readable summaries** — what it is, key features, verdict
- **"Look → report → forget-or-install"**: glance at a site/tool, briefly tell user what it is. Not needed? Say so and move on. Needed? Install and use it. No lingering.
- Navigate and click to explore deeper when needed
- Extract only the information relevant to the question
- Use Selenium+UC when sites detect bots
- Use `jq` / `pup` for quick terminal parsing instead of Python when possible

### DO NOT:
- **NEVER** use `curl` + JSON parsing to "browse" a website — that dumps raw data into session context. The user is *extremely* sensitive about this.
- **NEVER** dump entire API responses, JSON objects, or raw HTML into your reply
- **NEVER** paste long output blocks from curl/github API calls
- Over-explain with walls of text — brief and actionable
- Install browser-heavy packages (playwright, puppeteer) without user approval — they take disk space
- When user says "look at this URL/link", do NOT reach for curl first — always use the browser

## Pitfalls

- **Hermes venv Python is 3.11**, system Python is 3.12. Browser packages must be installed in the venv: `/usr/local/lib/hermes-agent/venv/bin/python -m pip install <pkg>`. If `execute_code` sandbox can't find a package, add `/usr/local/lib/python3.12/dist-packages` to `sys.path`.
- **greenlet C extension** — if you get `ModuleNotFoundError: No module named 'greenlet._greenlet'`, the package was installed for the wrong Python version. Reinstall in the correct venv.
- **Chromium deps** — on fresh Ubuntu, `playwright install-deps chromium` needs system packages (libnss3, libgbm1, etc.). If it times out, install them manually via apt.
- **Long pages** — use `page.locator()` with specific selectors instead of `page.content()` which dumps the entire DOM.
- **undetected-chromedriver version_main** — must match installed Chromium major version. Check with `chromium-browser --version`.
- **Tor not running** — run `service tor start` before using SOCKS5 proxy on 9050.
- **Tesseract languages** — only `eng`, `rus`, `osd` installed. For more: `apt-get install tesseract-ocr-<lang>`.
- **2captcha needs API key** — set `TWOCAPTCHA_API_KEY` in `.env` before using.
- **Vision for screenshots** — Z.AI GLM-4.6V-Flash configured as auxiliary vision model. Screenshots from browser can be sent to vision for analysis.
- **`execute_code` sandbox path mismatch** — the sandbox runs in `/tmp/hermes_sandbox_*/` with its own sys.path. If a package installed in the venv isn't found, prepend: `sys.path.insert(0, '/usr/local/lib/hermes-agent/venv/lib/python3.11/site-packages')`. If a package is only in system python 3.12, prepend: `sys.path.insert(0, '/usr/local/lib/python3.12/dist-packages')`.
