"""Docker entrypoint script tests."""

from pathlib import Path


def test_entrypoint_exec_mode_when_args_passed():
    script = (
        Path(__file__).resolve().parents[1] / "scripts" / "docker_entrypoint.sh"
    ).read_text(encoding="utf-8")
    assert 'exec "$@"' in script
    assert 'if [ "$#" -gt 0 ]' in script


def test_compose_runs_single_process_per_service():
    compose = (
        Path(__file__).resolve().parents[1] / "docker-compose.yml"
    ).read_text(encoding="utf-8")
    assert 'command: ["python", "run.py"]' in compose
    assert 'command: ["python", "run_web.py"]' in compose
    assert "trueconf-admin-bot" in compose
    assert "trueconf-admin-web" in compose
