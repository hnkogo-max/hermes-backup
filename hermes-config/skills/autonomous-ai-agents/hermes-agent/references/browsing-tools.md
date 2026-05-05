# Browsing Tools — Full Setup & Troubleshooting

## Environment

- **Venv Python:** 3.11 at `/usr/local/lib/hermes-agent/venv/`
- **System Python:** 3.12 at `/usr/lib/python3/dist-packages/`
- **Node.js:** 22 via nvm at `/root/.nvm/versions/node/v22.22.2/bin/node`
- **⚠️ Always install Python packages into the venv**, not system Python (version mismatch causes greenlet/C extension errors)

## Full Installation Sequence

### 1. Playwright (headless browsing)
```bash
/usr/local/lib/hermes-agent/venv/bin/python -m ensurepip  # if pip missing
/usr/local/lib/hermes-agent/venv/bin/python -m pip install playwright
playwright install chromium
apt-get install -y libnss3 libnspr4 libatk1.0-0 libatk-bridge2.0-0 libcups2 libdrm2 libxkbcommon0 libxcomposite1 libxdamage1 libxrandr2 libgbm1 libpango-1.0-0 libcairo2 libasound2t64 libxshmfence1
```

**Pitfall:** `execute_code` sandbox uses venv Python but may not have packages on sys.path. Fix:
```python
import sys
sys.path.insert(0, '/usr/local/lib/hermes-agent/venv/lib/python3.11/site-packages')
from playwright.sync_api import sync_playwright
```

### 2. Selenium + undetected-chromedriver (anti-detection)
```bash
/usr/local/lib/hermes-agent/venv/bin/python -m pip install selenium undetected-chromedriver
apt-get install -y chromium-browser  # full browser, not just headless shell
```

Usage:
```python
import sys
sys.path.insert(0, '/usr/local/lib/hermes-agent/venv/lib/python3.11/site-packages')
import undetected_chromedriver as uc
options = uc.ChromeOptions()
options.add_argument('--headless=new')
options.add_argument('--no-sandbox')
options.add_argument('--disable-dev-shm-usage')
driver = uc.Chrome(options=options, version_main=147)
```

### 3. Tesseract OCR (CAPTCHA text recognition)
```bash
apt-get install -y tesseract-ocr tesseract-ocr-rus
/usr/local/lib/hermes-agent/venv/bin/python -m pip install pytesseract Pillow
```
Languages: eng, rus, osd

### 4. Additional tools
```bash
apt-get install -y yt-dlp ffmpeg jq tor
/usr/local/lib/hermes-agent/venv/bin/python -m pip install httpx beautifulsoup4 lxml pysocks fake-useragent 2captcha-python

# pup (HTML parser CLI)
curl -sL "https://github.com/ericchiang/pup/releases/download/v0.4.0/pup_v0.4.0_linux_amd64.zip" -o /tmp/pup.zip
unzip -o /tmp/pup.zip -d /usr/local/bin/ && chmod +x /usr/local/bin/pup
```

### 5. SearXNG (self-hosted search, unlimited)
```bash
apt-get install -y docker.io
systemctl start docker && systemctl enable docker

# Config at /root/searxng/settings.yml
docker run -d \
  --name searxng \
  --restart unless-stopped \
  -v /root/searxng/settings.yml:/etc/searxng/settings.yml:ro \
  -p 8888:8080 \
  searxng/searxng:latest
```
- URL: `http://localhost:8888`
- JSON API: `http://localhost:8888/search?q=QUERY&format=json`
- Default lang: ru
- Engines: Google, DuckDuckGo, Brave, Bing, Wikipedia, Yandex

### 6. Bright Data MCP (web access without blocks)
```bash
# Requires Node.js 22+ (v18 too old — File not defined error)
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
source ~/.nvm/nvm.sh && nvm install 22
npm install -g @brightdata/mcp
```

MCP config in `~/.hermes/config.yaml`:
```yaml
mcp_servers:
  brightdata:
    command: /root/.nvm/versions/node/v22.22.2/bin/npx
    args:
      - "@brightdata/mcp"
    env:
      API_TOKEN: ${BRIGHTDATA_API_TOKEN}
```

Env: `BRIGHTDATA_API_TOKEN=` in `~/.hermes/.env`
5000 requests/month free tier.

### 7. VK API (group management + limited parsing)
- Group token in `.env` as `VK_API_KEY`
- Group: «Беседы у сапожника на кухне» (id: 184308400, @shuzbi)
- **Token permissions:** photos, docs, messages, wall, manage, stories, market
- **Can do:** group info on any group, user info on any user, full admin on our group
- **Cannot do (group token limitation):** groups.getMembers, wall.get on other groups, friends.get, groups.search — need user token for full parsing
- API base: `https://api.vk.com/method/` with `v=5.131`
- Check permissions: `groups.getTokenPermissions`
- Get group ID from token: `groups.getById`

## Troubleshooting

| Issue | Cause | Fix |
|-------|-------|-----|
| `ModuleNotFoundError: playwright` | Package in system Python, not venv | Install into venv + sys.path.insert |
| `No module named 'greenlet._greenlet'` | Python version mismatch (3.12 vs 3.11) | Install into venv, not system |
| `ReferenceError: File is not defined` | Node.js too old for @brightdata/mcp | Upgrade to Node 22+ via nvm |
| `unknown version: 72` (NekoRay) | Old sing-box Reality bug | Use Hiddify v4.1.1+ instead |
