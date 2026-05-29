"""Run messenger bot and web dashboard together: python run_all.py

On Windows/Linux locally. For Docker prefer: docker compose up (services bot + web).
"""

from __future__ import annotations

import logging
import subprocess
import sys
import time

from bot.logging_setup import setup_logging

logger = logging.getLogger(__name__)


def main() -> None:
    setup_logging()
    logger.info("Starting bot and web as separate processes (recommended for stability)")

    web = subprocess.Popen(
        [sys.executable, "run_web.py"],
        name="web-dashboard",
    )
    bot = subprocess.Popen(
        [sys.executable, "run.py"],
        name="messenger-bot",
    )
    logger.info("web pid=%s | bot pid=%s", web.pid, bot.pid)
    logger.info("Web dashboard: http://127.0.0.1:8080")

    try:
        while True:
            web_code = web.poll()
            bot_code = bot.poll()
            if web_code is not None:
                logger.error("Web process exited with code %s", web_code)
                bot.terminate()
                sys.exit(web_code or 1)
            if bot_code is not None:
                logger.error("Bot process exited with code %s", bot_code)
                web.terminate()
                sys.exit(bot_code or 1)
            time.sleep(2)
    except KeyboardInterrupt:
        logger.info("Stopped by user")
        web.terminate()
        bot.terminate()
        web.wait(timeout=10)
        bot.wait(timeout=10)


if __name__ == "__main__":
    main()
