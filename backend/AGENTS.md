# Backend

Part 2 is a minimal Python 3.12 FastAPI service. `app/main.py` serves temporary HTML from `app/index.html` at `/` and JSON from `/api/health`. The HTML fetches the API from the same origin. Part 3 replaces the HTML with the exported frontend. No authentication, database, or AI endpoints exist yet.

`pyproject.toml` and `uv.lock` manage dependencies with uv. Run `uv sync --group dev` and `uv run pytest` from `backend/` for the route tests in `tests/`. The root Dockerfile runs the app with Uvicorn on port 8000. The root compose file maps port 8000 and mounts `data/` for future SQLite storage.