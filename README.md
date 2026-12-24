# Book Club — clean project workspace

This repository contains the Book Club web frontend and Spring Boot backend.

## Folders

- `frontend/` — React and Vite web app
- `backend/` — Spring Boot API and Maven wrapper. Uploaded book files are stored locally under `backend/uploads/` and are not part of Git.
- `docs/` — shared project documentation
- `contributions/` — member story snapshots and their notes

## Prerequisites

- Java 21
- Node.js and npm
- PostgreSQL

Create the `bookclub` database in PostgreSQL before starting the API. The
backend applies its Flyway migrations when it starts.

## Run the backend (PowerShell)

From the repository root in a VS Code PowerShell terminal:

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

Keep this terminal open. The API runs at `http://localhost:8080`.

## Run the frontend

Open a second terminal:

```powershell
Set-Location .\frontend
npm install
npm run dev
```

Open the URL Vite prints (usually `http://localhost:5173`).
