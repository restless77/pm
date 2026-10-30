# Existing frontend

This is a standalone Next.js 16 App Router demo in `frontend/`, using React 19, TypeScript, Tailwind CSS 4, and `@dnd-kit`. It is not yet configured for static export, Docker, authentication, a backend, a database, or AI chat.

- `src/app/page.tsx` renders `KanbanBoard`; `layout.tsx` loads fonts and metadata, and `globals.css` defines the visual theme.
- `src/lib/kanban.ts` defines `BoardData`: an ordered array of five columns (`id`, `title`, ordered `cardIds`) and a map of cards (`id`, `title`, `details`). `initialData` contains eight demo cards. `moveCard` handles drag/reorder; `createId` generates client-side card IDs.
- `src/components/KanbanBoard.tsx` owns board state in React memory. It handles column renaming, adding/removing cards, and drag/drop. Changes disappear on reload.
- `KanbanColumn.tsx`, `KanbanCard.tsx`, `KanbanCardPreview.tsx`, and `NewCardForm.tsx` render the board, sortable cards, drag preview, and add-card form. Existing cards show title/details and can be removed, but cannot yet be edited.
- `src/lib/kanban.test.ts` tests card movement; `src/components/KanbanBoard.test.tsx` tests render, rename, add, and remove with Vitest and Testing Library. `tests/kanban.spec.ts` covers rendering, add, and drag with Playwright.
- `package.json` scripts: `npm run dev`, `npm run build`, `npm run lint`, `npm run test:unit`, `npm run test:e2e`. Playwright currently starts a Next.js dev server on port 3000.

Keep the current design and demo interactions intact while introducing the static FastAPI deployment, then authentication, persistence, card editing, and chat in the order specified by `docs/PLAN.md`. Keep this inventory updated as the frontend changes.
