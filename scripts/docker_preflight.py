"""Validate configuration before Docker start (no secrets printed)."""

from __future__ import annotations

import sys


def main() -> int:
    try:
        from bot.config import load_settings

        s = load_settings()
    except Exception as exc:
        print(f"PREFLIGHT FAIL: {exc}", file=sys.stderr)
        return 1

    missing = []
    if not s.api_token:
        missing.append("TRUECONF_API_TOKEN")
    if not s.bot_login:
        missing.append("TRUECONF_BOT_LOGIN")
    if not s.bot_password:
        missing.append("TRUECONF_BOT_PASSWORD")
    if not s.admin_login:
        missing.append("TRUECONF_ADMIN_LOGIN")

    if missing:
        print(f"PREFLIGHT FAIL: missing {', '.join(missing)}", file=sys.stderr)
        return 1

    print(
        f"PREFLIGHT OK | server={s.server} | https={s.https} | "
        f"verify_ssl={s.verify_ssl} | admin={s.admin_login} | bot={s.bot_login}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
