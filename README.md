# Book Club

Book Club is a reading-community application with a React web client, a Flutter mobile client, a Spring Boot API, and a PostgreSQL database.

## Repository structure

- `backend/` — Spring Boot REST API, authentication, business rules, and persistence.
- `frontend/` — the main React and Vite web application.
- `mobile/` — the Flutter mobile application, which uses the same backend API.
- `docs/` — shared project documentation and API specifications.
- `pgadmin.sql` — PostgreSQL setup material.

Book cover images and PDF bytes are stored in PostgreSQL in a separate `livre_fichier` table, keeping large media out of catalogue queries. On startup, the backend copies matching legacy files from `backend/uploads/` into PostgreSQL and leaves the source files in place as a backup. This backfill can only migrate files available on the machine running the backend; it does not transfer files from another developer’s computer. A fresh database also starts without the users and book records from a developer’s local database.

The `main` branch contains the current application. Member contribution snapshots are kept on the backup branch `backup-before-remove-contributions-2026-12-30`.

## Requirements

- Java 21
- Node.js and npm
- PostgreSQL
- Flutter SDK (only when running the mobile client)

Create a PostgreSQL database named `bookclub`. The backend defaults to `localhost:5432`, database user `postgres`, and reads the password from `DB_PASSWORD`. It also requires a Base64-encoded `JWT_SECRET` containing at least 32 bytes. For admin-account setup and other backend settings, see [`backend/README.md`](backend/README.md).

## Run the backend (PowerShell)

From the repository root, start the API:

```powershell
Set-Location .\backend
$env:DB_PASSWORD = Read-Host 'PostgreSQL password'
$bytes = New-Object byte[] 32
$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
$rng.GetBytes($bytes)
$env:JWT_SECRET = [Convert]::ToBase64String($bytes)
$rng.Dispose()
.\mvnw.cmd spring-boot:run
```

Keep this terminal open. The API listens at `http://localhost:8080`.

## Run the web app

Open a second terminal at the repository root:

```powershell
Set-Location .\frontend
npm install
npm run dev
```

Open the URL Vite prints, usually `http://localhost:5173`. The web app uses `http://localhost:8080` for the API by default; set `VITE_API_URL` to use another address. See [`frontend/README.md`](frontend/README.md).

## Run the mobile app

Start the backend, then open a terminal at the repository root:

```powershell
Set-Location .\mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

The address above is for an Android emulator. For a physical Android device, use the computer’s local network address instead, for example `http://192.168.1.20:8080`. See [`mobile/README.md`](mobile/README.md) for details.
