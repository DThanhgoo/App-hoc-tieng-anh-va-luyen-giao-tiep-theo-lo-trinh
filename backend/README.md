# English Roadmap Backend

## Stack and local ports

- Java 21
- Spring Boot 4.2.1
- MySQL 8.4 (Docker Compose)
- MySQL host port: `127.0.0.1:3307` (container port `3306`)
- Spring Boot API port: `8080`

## Prerequisites

- JDK 21 on `PATH`
- Docker Desktop with Docker Compose
- PowerShell on Windows
- Firebase Application Default Credentials for calls that verify real Firebase ID tokens

Check Java with:

```powershell
java -version
```

## Configure local environment

Run commands from the `backend/` directory:

```powershell
Copy-Item .env.example .env
notepad .env
```

Replace every `CHANGE_ME_...` value with local development configuration. Keep `.env` private; the repository-level `.gitignore` excludes it. Local database passwords belong only in this ignored `.env` file. Do not put Firebase service-account JSON files or private keys in the repository or commit any credentials.

Docker Compose reads `.env` when starting MySQL. Spring Boot and the MySQL integration test read process environment variables instead, so load the local values into the current PowerShell process without printing them:

```powershell
Get-Content .env | ForEach-Object {
    if ($_ -match '^\s*([^#=]+)=(.*)$') {
        [Environment]::SetEnvironmentVariable($Matches[1].Trim(), $Matches[2], 'Process')
    }
}
```

Keep values unquoted in `.env`. Open a new PowerShell process and repeat this step when needed.

## Firebase credentials

`FirebaseConfig` uses Google Application Default Credentials. Use an approved ADC login, or set `GOOGLE_APPLICATION_CREDENTIALS` to an absolute path to a credential file **outside the repository**. Set `FIREBASE_PROJECT_ID` to the matching Firebase project. Never commit the credential file, Firebase ID tokens, or credential values. MVC/unit tests mock Firebase Auth and do not require a private key.

## Start the backend

Start the MySQL 8.4 container (the named volume preserves its data):

```powershell
docker compose up -d mysql
```

Start Spring Boot:

```powershell
.\mvnw.cmd spring-boot:run
```

The API listens on port `8080`. Verify the public health endpoint from another PowerShell window:

```powershell
Invoke-RestMethod http://127.0.0.1:8080/api/v1/health
```

Expected response: `status: ok`. Authenticated endpoints require `Authorization: Bearer <Firebase ID token>`.

Stop MySQL without deleting its data:

```powershell
docker compose stop mysql
```

Do not use `docker compose down -v`, Flyway clean/repair, or any database reset command for this workspace. Hibernate is configured with `ddl-auto=validate`; migrations V1 and V2 are not to be edited after application.

## P0 demo

Swagger UI is available at `http://127.0.0.1:8080/swagger-ui/index.html`,
with the OpenAPI document at `/v3/api-docs`. Use **Authorize** with an
ID token for the shared Firebase project and sync the user with `POST /api/v1/me/sync`.

- Placement returns 20 questions. Submit once with a new `Idempotency-Key`
  UUID and replay with the same UUID to verify the same attempt ID. Read
  the latest recommendation with `GET /api/v1/placement/attempts/latest`.
- Confirm a level and load the roadmap. Quiz scores at least 70% open
  the next lesson. Failed retries retain the best score and completion.
  Listening attempts are recorded separately.
- Use `GET /api/v1/scenarios` for the current level. Completing the same
  scenario twice returns success and retains one completion record.
- To verify live AI, configure `GEMINI_API_KEY` in the process environment
  or ignored local `.env`. The configurable `GEMINI_MODEL` defaults to
  `gemini-3.1-flash-lite`. Create a conversation, send a short non-sensitive
  practice message with a UUID, then retry it with the same UUID. Verify the
  reply and message IDs match and that the history contains only one pair.
  Without a configured key the message endpoint reports `503 AI_UNAVAILABLE`.

Flyway applies V3 and V4 on startup. MySQL integration tests exercise the
P0 APIs with Firebase test doubles. AI tests exercise HTTP error handling
with simulated transport responses. A live AI smoke test requires a team API key.

### Pre-demo verification for PR #8

| Check | Result | Evidence |
|---|---|---|
| Backend test suite with MySQL 8.4 | PASS | Maven reported 34 passed, 0 failed, 0 skipped. |
| Backend from Android emulator | PASS | The emulator reached `http://10.0.2.2:8080/api/v1/health` and received HTTP 200. |
| Flutter build with Firebase configuration | PASS | The APK built from `develop` at `997fcfe`, installed on `Roadmap_Demo_API_35`, and opened the login screen. |
| Firebase sign-in and authenticated app requests | BLOCKED | The latest screen check still showed the login screen. A successful sign-in and profile sync were not observed. |
| Gemini live conversation | BLOCKED | The backend's local `.env` did not contain a configured `GEMINI_API_KEY` when checked. No live Gemini reply was verified. |

To finish the live check, save the team key in `backend/.env` and restart
the backend. Sign in on the emulator, select a level if prompted, then open
**Hội thoại với AI**. Send a short practice message and verify that a reply
appears and is still visible after reopening the same session.

## Tests

### Mốc tích hợp học tập

Sau khi đồng bộ hồ sơ với `POST /api/v1/me/sync`, dùng Firebase ID token
trên các request sau:

1. `PUT /api/v1/me/learning-profile` với
   `{"level":"A1","source":"SELF_SELECTED","dailyGoalMinutes":15}`.
2. `GET /api/v1/roadmap` và `GET /api/v1/me/progress`.
3. Lấy ID bài có trạng thái `AVAILABLE` từ lộ trình rồi gọi
   `GET /api/v1/lessons/{lessonId}`.

Ba API đọc trả `409 LEVEL_REQUIRED` nếu hồ sơ chưa chọn trình độ.
Chi tiết bài khóa hoặc bài thuộc trình độ khác trả `403 LESSON_LOCKED`.
Tiến độ đọc từ `user_progress` theo trình độ hiện tại. Việc tạo lượt kiểm
tra đầu vào và ghi tiến độ từ bài nộp thuộc các mốc tiếp theo.

Run the normal Maven suite:

```powershell
.\mvnw.cmd test
```

The MySQL integration test is opt-in through the `mysql.integration` JVM property. Run all tests with it enabled:

```powershell
.\mvnw.cmd '-Dmysql.integration=true' test
```

This test requires `MYSQL_PASSWORD` in the current process environment and a reachable MySQL database at `127.0.0.1:3307`. It tests concurrent upsert/idempotency and preservation of the edited name, selected level, and daily goal. It uses a randomly generated `be04-...` Firebase UID and deletes only that test profile in cleanup; it does not reset tables or delete seed content.

## Bootstrap status: BE-01–BE-04

| Task | Current implementation |
|---|---|
| BE-01 | Java 21 / Spring Boot 4.2.1 backend bootstrap, `GET /api/v1/health`, environment-based MySQL configuration |
| BE-02 | Flyway V1 schema and V2 learning-content seed are present; this work did not modify either migration |
| BE-03 | Firebase Admin token verification and stateless Spring Security; missing/invalid-token MVC tests use a mocked Firebase Auth bean |
| BE-04 | User/Level entities and repositories; `/api/v1/me/sync`, `GET /api/v1/me`, `PATCH /api/v1/me`; ownership is derived from the verified Firebase principal |

### Verification recorded for this workspace

- `.\mvnw.cmd test`: **11 tests, 10 passed, 0 failed, 1 skipped**. The skipped test is the opt-in MySQL integration test.
- `.\mvnw.cmd '-Dmysql.integration=true' test`: **11 tests, 10 passed, 0 failed, 1 error, 0 skipped**. The integration test stopped before connecting because `MYSQL_PASSWORD` was absent from the process environment.
- The MySQL port was reachable, but persistence against MySQL was not verified. The MVC tests exercise health, authentication responses, profile request validation, ownership input handling, and not-found behavior with Firebase/service mocks.
- **End-to-end is not marked PASS.** Real Firebase token verification and profile persistence against the configured MySQL instance still need integration verification.
