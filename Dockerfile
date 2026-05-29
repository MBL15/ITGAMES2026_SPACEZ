# TrueConf Admin Bot + Web Dashboard (SpaceZ / IT Games 2026)
FROM python:3.12-slim-bookworm

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    BOT_STATE_FILE=/app/data/bot_state.json \
    WEB_HOST=0.0.0.0 \
    WEB_PORT=8080

# libmagic — file type detection for python-trueconf-bot on Linux
RUN apt-get update \
    && apt-get install -y --no-install-recommends libmagic1 \
    && rm -rf /var/lib/apt/lists/*

COPY requirements-docker.txt requirements.txt
RUN pip install --upgrade pip \
    && pip install -r requirements.txt

COPY bot/ bot/
COPY run.py run_web.py run_all.py ./

RUN mkdir -p /app/data

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=10s --start-period=45s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/api/health', timeout=5)"

# Bot (WebSocket) + web dashboard in one container
CMD ["python", "run_all.py"]
