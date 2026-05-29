# TrueConf Admin Bot + Web Dashboard (SpaceZ / IT Games 2026)
FROM python:3.12-slim-bookworm

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    BOT_STATE_FILE=/app/data/bot_state.json \
    WEB_HOST=0.0.0.0 \
    WEB_PORT=8080

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        libmagic1 \
    && rm -rf /var/lib/apt/lists/*

COPY requirements-docker.txt requirements.txt
RUN pip install --upgrade pip \
    && pip install -r requirements.txt

COPY bot/ bot/
COPY run.py run_web.py run_all.py ./
COPY scripts/docker_entrypoint.sh /entrypoint.sh
COPY scripts/docker_preflight.py scripts/docker_preflight.py
RUN chmod +x /entrypoint.sh \
    && mkdir -p /app/data

EXPOSE 8080

ENTRYPOINT ["/entrypoint.sh"]
# docker compose overrides with: python run.py / python run_web.py
CMD ["python", "run_all.py"]
