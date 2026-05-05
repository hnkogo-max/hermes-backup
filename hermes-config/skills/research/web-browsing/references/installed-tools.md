# Installed Web Tools — Environment Inventory

Last updated: 2026-05-05

## Browsers & Drivers

| Tool | Version | Path/Install |
|------|---------|--------------|
| Chromium (full) | 147.0.7727.116 | `/usr/bin/chromium-browser` (snap) |
| Chromium headless shell (Playwright) | 147.0.7727.15 | `~/.cache/ms-playwright/chromium_headless_shell-1217` |
| undetected-chromedriver | 3.5.5 | venv pip |

## Python Packages (in `/usr/local/lib/hermes-agent/venv/`)

| Package | Version | Purpose |
|---------|---------|---------|
| playwright | 1.59.0 | Headless browser automation |
| selenium | 4.43.0 | Browser automation (UC base) |
| undetected-chromedriver | 3.5.5 | Anti-bot-detection Chrome |
| pytesseract | 0.3.13 | Tesseract OCR Python wrapper |
| Pillow | 12.2.0 | Image processing for OCR |
| httpx | 0.28.1 | HTTP client (HTTP/2) |
| beautifulsoup4 | 4.14.3 | HTML parsing |
| lxml | 6.1.0 | Fast XML/HTML parsing |
| pysocks | 1.7.1 | SOCKS proxy (Tor) |
| fake-useragent | — | Rotating user-agent strings |
| 2captcha-python | 2.0.6 | reCAPTCHA/hCaptcha solving API |

## System Tools

| Tool | Version | Purpose |
|------|---------|---------|
| tesseract-ocr | 5.3.4 | OCR engine (langs: eng, rus, osd) |
| yt-dlp | 2024.04.09 | Video/audio downloader |
| ffmpeg | 6.1.1 | Media conversion |
| jq | 1.7 | JSON CLI parser |
| pup | 0.4.0 | HTML CLI parser |
| tor | 0.4.8.10 | Anonymity proxy (SOCKS5 on 127.0.0.1:9050) |

## Important Notes

- **Hermes venv Python**: 3.11.15 — all pip packages must go here: `/usr/local/lib/hermes-agent/venv/bin/python -m pip install <pkg>`
- **System Python**: 3.12 — don't install web tools here, they won't be importable from `execute_code`
- **Chromium version_main for UC**: 147 (must match installed Chromium)
- **2captcha**: needs API key in `.env` as `TWOCAPTCHA_API_KEY`
- **Tor**: must start with `service tor start` before use
- **Tesseract languages**: only eng + rus + osd installed. More: `apt-get install tesseract-ocr-<lang>`
