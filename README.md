# Basic App: Frontend + Backend + DB + API Gateway

A tiny todo app, built only to practice Dockerizing a multi-service system.

```
Browser --> gateway (nginx :8080) --+--> frontend (nginx, static HTML)
                                    +--> /api/*  --> backend (Node/Express :3000) --> db (Postgres :5432)
```

| Service  | Tech            | Internal port | Files                          |
|----------|-----------------|---------------|--------------------------------|
| gateway  | nginx           | 80            | gateway/nginx.conf             |
| frontend | static HTML     | 80 (nginx)    | frontend/index.html            |
| backend  | Node 20 Express | 3000          | backend/server.js, package.json|
| db       | PostgreSQL 16   | 5432          | db/init.sql                    |

Only the **gateway** should be published to the host (e.g. `8080:80`).

## Backend environment variables
`DB_HOST` (use the DB service name), `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME` (`todos`), `PORT` (`3000`)

## Your tasks (no Dockerfiles are provided on purpose)
1. Write `backend/Dockerfile` (node:20-alpine, copy package*.json first for layer caching, `npm ci --omit=dev`, run as non-root).
2. Write `frontend/Dockerfile` (nginx:alpine serving `index.html`).
3. Write `gateway/Dockerfile` (nginx:alpine with `nginx.conf` as the default config) or mount it as a volume.
4. Run Postgres from the official `postgres:16-alpine` image, mount `db/init.sql` into `/docker-entrypoint-initdb.d/`, and use a named volume for data.
5. Write `docker-compose.yml` that ties it together: one custom network, a `depends_on` with a DB healthcheck, secrets in a `.env` file (not hardcoded), and only the gateway port exposed.
6. Add a `.dockerignore` to each service.

## Test it
- http://localhost:8080 shows the todo list
- http://localhost:8080/api/health returns `{"status":"ok","db":"up"}`
- `docker compose down` then `up` again: the todos should still be there (volume works)
- `docker compose down -v`: data is wiped and re-seeded from `init.sql`

## Stretch goals
- Multi-stage build for the backend, then compare image sizes
- Add a healthcheck to the backend
- Try `docker compose up --scale backend=2` and see what happens
