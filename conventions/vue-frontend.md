# Convention — Vue 3 Frontend

Audience: IMPLEMENT and QA agents.

## Stack

| Concern | Choice |
|---|---|
| Framework | Vue 3 (`<script setup lang="ts">`, Composition API) |
| Build | Vite |
| Language | TypeScript `strict: true` |
| Routing | Vue Router |
| Server state | `@tanstack/vue-query` |
| Client state | Pinia (auth/session, UI only, not server data) |
| Forms/validation | `vee-validate` + `zod` (schemas mirror backend DTO validation) |
| HTTP | thin `fetch` wrapper in `src/api/client.ts` (credentials, CSRF, error envelope) |
| Unit/component tests | Vitest + `@vue/test-utils` |
| E2E | Playwright |
| Lint/format | ESLint (`eslint-plugin-vue`, `typescript-eslint`) + Prettier |

## Layout

```text
frontend/src/
├── api/client.ts            # base client, error envelope parsing, CSRF
├── app/                     # router, layouts, providers
├── features/<feature>/
│   ├── api.ts               # typed calls to /api/v2/<feature>
│   ├── types.ts             # mirrors backend DTOs
│   ├── schemas.ts           # zod schemas (mirror BR validation)
│   ├── composables/
│   ├── components/
│   ├── pages/
│   └── __tests__/
├── shared/                  # design system components, utils
└── stores/                  # pinia stores (auth, ui)
```

## Rules

1. **Parity of UX, not markup**: reproduce every user-visible behavior from the Blade view listed in the spec (fields, messages, redirects, flash messages, disabled states). Pixel parity is not required unless the spec says so.
2. **Validation messages** must match the legacy messages recorded in the spec (or the approved replacements from H1).
3. Client validation is a UX convenience only. The backend remains authoritative.
4. **Routing**: SPA routes live under `/app/...`. Each migrated Blade route maps to an SPA route in the spec's mapping table.
5. **Auth**: follow ADR-001. Never store tokens in `localStorage` unless the ADR explicitly allows it.
6. **Accessibility**: labels on inputs, keyboard navigation, visible focus, `aria-live` for errors.
7. **No business rules only in the frontend.** If a rule exists in the UI, it must also exist in the Go service.

## Commands (must pass)

```bash
cd frontend
npm ci
npx vue-tsc --noEmit
npx eslint .
npx vitest run
npx playwright test --grep @{{FEATURE_SLUG}}
npm run build
```
