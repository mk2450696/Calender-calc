---
title: web-calendar
emoji: 📅
colorFrom: green
colorTo: green
sdk: docker
app_port: 7860
pinned: false
---

# Web Calendar Application

An interactive calendar frontend running on HuggingFace Spaces.

## Configuration Secrets

To maintain persistence across container restarts, configure these repository secrets in your Space Settings:

| Secret | Description |
|--------|-------------|
| `CALENDAR_KEY` | The application key. |
| `CALENDAR_ROUTE` | The route used for internal communications (e.g., `/events`). |