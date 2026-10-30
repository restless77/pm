# Project Management MVP

Requires Docker Compose. Start with `.\scripts\start.ps1` on Windows or `sh scripts/start.sh` on macOS/Linux, then visit http://localhost:8000. Stop with `.\scripts\stop.ps1` or `sh scripts/stop.sh`.

Part 2 serves a temporary page that checks `/api/health`. The frontend replaces it in Part 3. The container reads the optional root `.env` at runtime (never in the image); `data/` is mounted for the future SQLite database. To run backend tests locally: `cd backend`, `uv sync --group dev`, `uv run pytest`.
