# Book Club mobile

Flutter client for the existing Book Club Spring Boot API. The mobile app has its own screens and adapts the web workflows to a phone layout; it does not run a second backend or store a separate library database.

## Included workflows

- Sign in with an existing Book Club reader account.
- Register a reader account from the mobile app using the shared Book Club authentication API.
- Browse the public book catalogue and add or remove favorites.
- Open a book’s reader ratings and reviews, with the average score and review count.
- View the personal favorites collection.
- View readers who favorited books shared by the signed-in reader.
- Add books, edit or delete books shared by the signed-in reader, and update reading status (US-04, US-05, US-13).
- Explore public and private reading groups, join by invitation code, and participate in group discussions.
- Create and manage groups as their organizer, including editing, deleting, inviting, and removing members.

The backend remains responsible for authentication, authorization, event-only book restrictions, and persistence. Mobile requests use the same Spring Boot API endpoints and DTOs as the React client.

## Run on an Android emulator

Start the Spring Boot backend on port `8080`, then from this directory run:

```powershell
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

`10.0.2.2` is the Android emulator address for the computer hosting the API. For a physical Android device, replace it with the computer's local network address, such as `http://192.168.1.20:8080`, and allow inbound access to port 8080. For Flutter web, use `http://localhost:8080`.

The API address can also be provided in Android Studio's Flutter run configuration using `--dart-define=API_BASE_URL=http://10.0.2.2:8080`.

## Notes

- The login uses the same email and password as the website. The access token is held in memory and cleared on sign-out; the reader signs in again after restarting the app.
- Android cleartext HTTP is enabled for local development. A deployed app should use the backend's HTTPS URL.
- This app calls `POST /api/auth/login`, `GET /api/livres`, reader favorites and books endpoints under `/api/lecteurs/me`, and the existing `/api/groupes` endpoints.

## Code structure

- `lib/main.dart` configures the API address and starts the app.
- `lib/app.dart` owns the app-level sign-in state and screen flow.
- `lib/theme/` contains the shared Book Club visual theme.
- `lib/services/` contains the HTTP client and backend repository.
- `lib/models/` contains API response models.
- `lib/screens/` contains the catalogue, book reviews, favorites, groups, personal book management, and sign-in/registration screens.
- `lib/widgets/` contains reusable book UI.
- Book forms use `file_picker` for optional cover and PDF attachments; the repository sends them to the existing multipart Spring Boot endpoints.
