"""Check Chatbot OAuth credentials (TRUECONF_BOT_LOGIN / PASSWORD)."""

from __future__ import annotations

import sys

import httpx

from bot.config import load_settings


def main() -> int:
    settings = load_settings()
    if not settings.bot_login or not settings.bot_password:
        print("FAIL: задайте TRUECONF_BOT_LOGIN и TRUECONF_BOT_PASSWORD в .env", file=sys.stderr)
        return 1

    scheme = "https" if settings.https else "http"
    host = settings.server.removeprefix("https://").removeprefix("http://").rstrip("/")
    port = 443 if settings.https else 80
    url = f"{scheme}://{host}:{port}/bridge/api/client/v1/oauth/token"

    print(f"Проверка бота: {settings.bot_login} @ {host}")
    print(f"URL: {url}")

    try:
        with httpx.Client(verify=settings.verify_ssl, timeout=15.0) as client:
            response = client.post(
                url,
                json={
                    "client_id": "chat_bot",
                    "grant_type": "password",
                    "username": settings.bot_login,
                    "password": settings.bot_password,
                },
            )
    except Exception as exc:
        print(f"FAIL: не удалось подключиться: {exc}", file=sys.stderr)
        return 1

    if response.status_code == 200:
        print("OK: логин и пароль бота приняты сервером")
        return 0

    print(f"FAIL: HTTP {response.status_code}", file=sys.stderr)
    print(response.text[:500], file=sys.stderr)
    if response.status_code == 401:
        print(
            "\nИсправьте в .env:\n"
            "  TRUECONF_BOT_LOGIN\n"
            "  TRUECONF_BOT_PASSWORD\n"
            "Убедитесь, что на сервере включён Chatbot Connector для этой учётки.",
            file=sys.stderr,
        )
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
