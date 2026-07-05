# Fantansia Backend

This backend serves the REST API for the app and persists data to PostgreSQL.

Run locally (install dependencies then start):

```bash
# from project root
cd backend
npm install
cp .env.example .env
# edit .env if needed
npm start
```

The backend reads database connection settings from `.env` using the following keys:

- `PGHOST`
- `PGPORT`
- `PGDATABASE`
- `PGUSER`
- `PGPASSWORD`
- `ADMIN_TOKEN`
- `PORT`

Endpoints:

- `GET /api/ping` — health check
- `POST /api/users` — create user (JSON)
- `GET /api/users/{id}` — fetch user
- `PUT /api/users/{id}` — update user
- `GET /api/matches?userId={id}` — list matches
- `POST /api/matches` — create match
- `POST /api/chats` — create chat
- `GET /api/chats/{chatId}/messages` — list messages
- `POST /api/chats/{chatId}/messages` — add message
- `POST /api/reports` — submit report
- `GET /admin/users` — admin list users
- `GET /admin/users/{id}` — admin fetch user
- `PUT /admin/users/{id}` — admin update user
- `POST /admin/reports/{id}/resolve` — admin resolve report
- `DELETE /admin/chats/{chatId}/messages/{messageId}` — admin delete message
- `GET /admin/users/{id}/export` — admin export user data
- `GET /admin/audit` — admin audit log

Notes:

- Data is persisted to PostgreSQL.
- Admin routes require `Authorization: Bearer <ADMIN_TOKEN>`.
- The database schema is auto-created on startup if it does not exist.
