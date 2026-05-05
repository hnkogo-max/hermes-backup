# 🏛️ Hermes Agent Backup

Полный бэкап конфигурации [Hermes Agent](https://github.com/nousresearch/hermes) — AI-агента с доступом к терминалу, браузеру, поиску, API и мессенджерам.

## 📁 Структура

```
hermes-config/
├── config.yaml          # Основной конфиг (провайдеры, модели, инструменты)
├── .env.example         # Шаблон переменных окружения (ключи — плейсхолдеры)
├── SOUL.md              # Личность и поведение агента
├── auth.json            # Авторизация
├── channel_directory.json  # Каналы доставки
├── kanban.db            # Kanban-доска задач
├── memories/            # Память агента (user profile + notes)
├── skills/              # Навыки (category/SKILL.md + references/templates)
├── cron/                # Cron-задачи
├── checkpoints/         # Чекпоинты сессий
└── hooks/               # Хуки
```

## 🔑 Восстановление

1. Установить Hermes: `pip install hermes-agent`
2. Скопировать `hermes-config/` в `~/.hermes/`
3. Скопировать `.env.example` → `.env` и заполнить ключи
4. Запустить: `hermes gateway start`

## ⚠️ Безопасность

- **Реальные ключи НЕ хранятся** в репозитории
- `config.yaml` использует `${ENV_VAR}` ссылки на `.env`
- `.env.example` содержит только плейсхолдеры
- Восстановление ключей — ответственность владельца

## 🛠 Подключённые сервисы

| Сервис | Назначение |
|--------|-----------|
| OpenRouter | LLM-провайдер |
| Fireworks | LLM |
| Poe/KiloCode | LLM (Kimi K2.5) |
| GLM/z.ai | LLM + Vision |
| Groq | Whisper STT |
| Exa | Семантический поиск |
| Tavily | Web extraction |
| Bright Data | Прокси/парсинг |
| VK API | Управление группой |
| GitHub | Управление репо |
| Telegram | Основной мессенджер |
| SearXNG | Метапоисковик (localhost) |

## 📋 Установленные инструменты

- Playwright + Chromium (headless browsing)
- Selenium + undetected-chromedriver (stealth browsing)
- Tesseract OCR (распознавание текста с картинок)
- yt-dlp + ffmpeg (загрузка видео/аудио)
- Tor + PySocks (анонимный доступ)
- 2captcha-python (решение капч)
- beautifulsoup4 + lxml (парсинг HTML)

---
*Автоматический бэкап от Hermes Agent • $(date)*
