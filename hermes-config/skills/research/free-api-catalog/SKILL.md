---
title: Free API Catalog & Discovery
name: free-api-catalog
description: Discover, filter, and extract free public APIs from curated repositories (public-apis, etc.) for integration projects
trigger: ["free api", "public apis", "api catalog", "find api", "api list", "no auth api"]
---

# Free API Catalog & Discovery

Guide for discovering and extracting free public APIs from curated repositories like `public-apis/public-apis` on GitHub.

## Primary Source

**public-apis/public-apis** — https://github.com/public-apis/public-apis
- 1400+ free APIs across 50+ categories
- Categorized: Animals, ML, Weather, Finance, Geocoding, etc.
- Auth column: `apiKey`, `OAuth`, or `No` (open)
- HTTPS column: Yes/No
- CORS column: Yes/No/Unknown

## Quick Extraction Methods

### 1. Category Listing
List all categories in the catalog:
```bash
curl -sL "https://raw.githubusercontent.com/public-apis/public-apis/master/README.md" | \
  grep -E "^### " | sed 's/^### //'
```

### 2. APIs in Specific Category
Extract all APIs from a category (e.g., Machine Learning):
```bash
curl -sL "https://raw.githubusercontent.com/public-apis/public-apis/master/README.md" | \
  awk '/^### Machine Learning/,/^### Music/' | \
  grep -E "^\| \[" | head -20
```

### 3. No-Auth APIs Only
Find APIs that work without authentication:
```bash
curl -sL "https://raw.githubusercontent.com/public-apis/public-apis/master/README.md" | \
  grep -E "^\| \[" | grep "| No |" | head -20
```

### 4. Specific API Details
Get full row for a named API:
```bash
curl -sL "https://raw.githubusercontent.com/public-apis/public-apis/master/README.md" | \
  awk '/^### Machine Learning/,/^### Music/' | \
  grep -E "^\| \[(DeepAI|OpenVisionAPI)\]"
```

## Column Meanings

| Column | Values | Meaning |
|--------|--------|---------|
| Auth | `apiKey` / `OAuth` / `No` | Authentication required |
| HTTPS | `Yes` / `No` | TLS encryption available |
| CORS | `Yes` / `No` / `Unknown` | Cross-Origin Resource Sharing enabled |

## Useful Categories for Common Tasks

**ML/AI:** Machine Learning, Artificial Intelligence, Computer Vision
**Data:** Open Data, Data Validation, Geocoding
**Content:** News, Entertainment, Books, Video
**Utility:** URL Shorteners, Email, Cloud Storage
**Dev Tools:** Development, Continuous Integration, Testing

## No-Auth Quick Wins

APIs that work immediately without keys:
- **OpenVisionAPI** — computer vision
- **Open-Meteo** — weather data
- **REST Countries** — country information
- **JSONPlaceholder** — test REST API
- **HTTP Cat/Dog** — HTTP status memes
- **RandomUser** — fake user data

## References
- `references/public-apis-categories.md` — full category index
- `references/no-auth-apis.md` — curated list of key-less APIs
