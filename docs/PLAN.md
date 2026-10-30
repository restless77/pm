# Project Management MVP plan

Work through the parts in order. Check off a task only after its tests and success criteria pass. Part 1 and Part 5 require user approval before proceeding. Keep the existing frontend design and the MVP scope in `AGENTS.md`.

Decisions already agreed:
- SQLite holds one board JSON document per user; the schema must allow additional users later, although only `user` / `password` can sign in now.
- A new user's board starts with the five columns and eight demo cards from `frontend/src/lib/kanban.ts`. Existing boards must never be overwritten on startup.
- Chat history lives in page memory only; reloading or closing the page clears it.
- The five column IDs and their order stay fixed; titles can change. Cards can be created, edited, moved, reordered, and removed.
- FastAPI serves the exported Next.js site and same-origin `/api` routes from one local Docker container. Keep the API key server-side and the SQLite file on a persistent local mount.

## Part 1: Plan and frontend inventory

- [x] Expand this plan with implementation steps, tests, and success criteria for all parts.
- [x] Describe the existing frontend, state model, tests, and gaps in `frontend/AGENTS.md`.
- [x] Review the plan with the user and record approval before starting Part 2 (approved).

Tests: Check the plan against root `AGENTS.md`, inspect the frontend source and current tests, and verify that the inventory describes what exists rather than planned features.

Success: The user approves the staged plan; no implementation work has begun.

## Part 2: Docker and FastAPI scaffolding

- [x] Add a minimal FastAPI app in `backend/`, managed with `uv`, with `GET /api/health` returning a small JSON response.
- [x] Serve temporary example HTML at `/` that requests `/api/health` and displays its result.
- [x] Add a Dockerfile and Docker configuration for a single container; document the local port, data mount, and runtime `.env` handling. Do not bake secrets into the image.
- [x] Add start/stop scripts for Windows, macOS, and Linux in `scripts/` and update `backend/AGENTS.md` with the actual backend layout.
- [x] Keep launch instructions short and reproducible.

Tests: FastAPI route tests for `/` and `/api/health`; build, start, open `/`, confirm the API result appears, stop, and restart the container with each applicable platform script.

Success: A single locally running container serves the HTML and a working same-origin API; start/stop scripts work on their target platforms.

Verified on Windows: backend route tests pass (2), Docker build/start/stop/restart and health check pass. macOS/Linux scripts have not been executed on their target platforms.

## Part 3: Serve the existing frontend

- [ ] Configure Next.js for static export and build it during the Docker build.
- [ ] Replace the temporary HTML with the exported site served at `/` by FastAPI; preserve `/api` routing and static assets. Resolve export-incompatible features, if any.
- [ ] Preserve the current board layout, sample data, and local interactions.

Tests: Run frontend unit tests and Playwright flows for board display, add/remove, rename, and drag/reorder; test FastAPI static serving and `/api/health`; smoke-test the production container, including refresh and assets.

Success: `/` shows the functional demo board through FastAPI in Docker, not a separate Next.js server.

## Part 4: Hardcoded sign-in

- [ ] Add backend login, current-session, and logout API routes using only `user` / `password`. Use a server-validated, HTTP-only cookie; do not store credentials in the frontend or use client-only access control.
- [ ] Add a login screen on `/` and gate the board on session state; show an error for invalid credentials and provide logout.
- [ ] Keep the demo board in frontend memory for now; database-backed board storage arrives in Part 6.

Tests: Backend tests for valid/invalid login, session, logout, and protected routes; frontend tests for signed-out, invalid login, signed-in, refresh, and logout flows; smoke-test through Docker.

Success: Signed-out visitors cannot see the board; the hardcoded account can sign in, refresh while signed in, and log out. No other credentials work.

## Part 5: Database design approval

- [ ] Propose a SQLite schema with users and exactly one board JSON document per user; specify user IDs, unique constraints, data path, initialization, and persistence across container restarts.
- [ ] Save the proposed board document shape as JSON in `docs/`, using the existing `BoardData` structure (fixed columns with card ID ordering plus a card map). Include the demo seed and define validation rules for IDs, references, and fixed columns.
- [ ] Explain how the hardcoded MVP account maps to its database row, how concurrent writes are handled simply, and how the mounted SQLite file is retained.
- [ ] Obtain user sign-off on the schema and document format before implementing Part 6.

Tests: Validate the sample JSON parses; review example create, rename, edit, move, and delete changes against the proposed rules and the frontend model.

Success: The user approves the SQLite schema and per-user JSON format; no database implementation has been started before approval.

## Part 6: Persistent board API

- [ ] Create/open the SQLite file at startup and create the schema if missing; initialize the hardcoded user's board from the demo data only when absent.
- [ ] Implement authenticated `GET /api/board` and `PUT /api/board` for the signed-in user's board; derive the user from the session, not a client-supplied user ID.
- [ ] Validate board documents against the approved shape and fixed-column rules; write updates atomically. Never return another user's board.
- [ ] Keep backend module layout and commands current in `backend/AGENTS.md`.

Tests: Backend unit/integration tests with temporary SQLite files for initial creation, valid mutations, invalid or dangling IDs, unauthorized access, per-user isolation, restart persistence, and an update that leaves the prior board intact when validation fails.

Success: An authenticated user can read and replace their valid board; changes survive API/container restarts and never cross user boundaries.

## Part 7: Connect frontend and backend

- [ ] Load the board from `/api/board` after sign-in; replace the in-memory demo as the source of truth with server-loaded board state.
- [ ] Persist rename, add, remove, drag, and reorder actions; add an edit-card UI for title and details, which the current demo lacks. Handle loading and failed saves without silently losing edits.
- [ ] Keep the fixed five-column layout and existing visual language.

Tests: Frontend unit tests for editing and save/error paths; full-stack tests for all board operations, refresh/relogin, and restart persistence; backend tests for any new behavior. Use isolated test data so runs do not alter the normal board.

Success: Every supported board change persists across reload and container restart; failed writes are visible and do not masquerade as saved.

## Part 8: OpenRouter connectivity

- [ ] Add a backend-only OpenRouter client using `OPENROUTER_API_KEY` from the runtime environment and model `openai/gpt-oss-120b`.
- [ ] Add a small protected test path or backend-only check to ask `2+2`; keep secrets and provider errors out of public responses.

Tests: Mock the provider for request, response, missing-key, and failure cases; run one explicitly authorized live `2+2` check with the configured key (may incur cost).

Success: The backend receives a correct answer from OpenRouter without exposing the key to the browser or container image.

## Part 9: Structured AI board updates

- [ ] Add a protected chat API that sends the signed-in user's latest board JSON, question, and page-provided conversation history to OpenRouter.
- [ ] Request structured output containing a reply and an optional updated board document. Validate any update with the same rules as `PUT /api/board` before atomically storing it; reject malformed changes without altering the board.
- [ ] Return the reply and the resulting board state to the frontend. The server need not persist chat history.

Tests: Mock structured replies for no change, one and multiple card changes, invalid JSON/schema, fixed-column changes, provider failure, and unauthorized requests; assert the stored board matches only valid updates.

Success: The AI can create, edit, or move multiple cards in one request; invalid output cannot corrupt or expose another user's board.

## Part 10: AI sidebar

- [ ] Build a responsive chat sidebar within the existing visual system; support question submission, conversation display, loading, and errors.
- [ ] Keep conversation history only in page memory and send it with each request. Clear it when the page closes/reloads or the user logs out.
- [ ] Apply the board returned by chat immediately so AI-driven changes appear without a manual refresh.

Tests: Component tests for send, reply, errors, history, and board refresh; browser tests for desktop/mobile layout, a no-change reply, multi-card AI changes, and reloading to confirm chat clears while board changes persist.

Success: The signed-in user can chat in the sidebar and see valid AI edits on the board immediately; chat history does not persist across reloads.