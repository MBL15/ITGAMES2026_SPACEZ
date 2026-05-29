#!/bin/sh
# If command is passed (docker compose), run only that process.
# Otherwise start web + bot together (docker run without override).
set -eu

if [ "$#" -gt 0 ]; then
  echo "[entrypoint] mode=single command=$*"
  python /app/scripts/docker_preflight.py || exit 1
  exec "$@"
fi

term_handler() {
  kill -TERM "$WEB_PID" "$BOT_PID" 2>/dev/null || true
  wait "$WEB_PID" "$BOT_PID" 2>/dev/null || true
  exit 0
}
trap term_handler TERM INT

echo "[entrypoint] Preflight: loading settings..."
python -c "from bot.config import load_settings; s=load_settings(); print('[entrypoint] server=', s.server, 'admin=', s.admin_login)"

echo "[entrypoint] Starting web dashboard on 0.0.0.0:${WEB_PORT:-8080}..."
python run_web.py &
WEB_PID=$!

echo "[entrypoint] Starting messenger bot..."
python run.py &
BOT_PID=$!

echo "[entrypoint] web pid=$WEB_PID bot pid=$BOT_PID"

while kill -0 "$WEB_PID" 2>/dev/null && kill -0 "$BOT_PID" 2>/dev/null; do
  sleep 2
done

echo "[entrypoint] ERROR: process exited (web=$WEB_PID bot=$BOT_PID)"
term_handler
exit 1
