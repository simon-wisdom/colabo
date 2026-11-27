# Colabo API contract (v1)

Everything here is **proposed** until the backend team confirms it. The frontend does not invent endpoints. Data shapes are in `docs/MODELS.md`. The methods the app needs are in `docs/REPOSITORIES.md`. This file records, per section, what the app expects from the server.

## Conventions

- **Base URL:** passed at build time with `--dart-define=API_BASE_URL=...`. Mock mode is the default (`USE_MOCK=true`).
- **Format:** JSON, `snake_case` keys, ISO 8601 UTC dates, money as integer kobo.
- **Auth:** `Authorization: Bearer <access token>` on every request after login.
- **Errors:** a non-2xx status with a body like `{ "message": "Human readable text", "details": { } }`. `message` is shown to the user for 400, 409 and 422. Other statuses use friendly text in the app.
- **Status mapping:** 401 unauthorized, 403 forbidden, 404 not found, 400/409/422 validation, 5xx server error.
- **401:** the app clears the session and opens Login. Endpoints where a bad credential is a normal answer (for example a wrong OTP) should answer 422, not 401, or the user is logged out.
- **Pagination:** list calls accept a `cursor` query value and return `{ "items": [], "has_more": false, "next_cursor": null }`.
- **Uploads:** `multipart/form-data` with a `file` field. The server returns a `MediaFile` with a `url`. Other calls then refer to that file.

## Sections

Sections are added here as each one is finished.

- A. Models and repository interfaces: see `docs/MODELS.md` and `docs/REPOSITORIES.md`.
- B. Core: no endpoints.
