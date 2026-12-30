# Book Club web application

This folder contains the active React and Vite web client. It communicates with the shared Spring Boot API in `../backend`; it does not contain a separate backend or database.

## Run locally

Start the backend first, then run these commands from this folder:

```powershell
npm install
npm run dev
```

Open the local URL printed by Vite, usually `http://localhost:5173`. The client uses `http://localhost:8080` as its API address by default. Set `VITE_API_URL` before running Vite to use another API address.

## Main source folders

- `src/pages/` — catalogue, account, book, event, group, and administration screens.
- `src/components/` — shared UI components, including book cards, covers, and the PDF reader.
- `src/auth/` — sign-in and guest-access components.
- `src/data/` — API client and data mapping helpers.
- `src/event-books/` — book selection and display components used by event screens.

The app entry point is `src/main.jsx`; `src/App.jsx` coordinates the main application screens and state.
