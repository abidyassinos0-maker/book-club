# Spring Boot authentication backend

This is the registration and login API used by the React authentication page.
It stores reader and administrator accounts in PostgreSQL and returns a JWT
after successful registration or login.

## Local setup

Use Java 21 and Maven. Create a PostgreSQL database named `bookclub`, then set:

- `DB_URL` (defaults to `jdbc:postgresql://localhost:5432/bookclub`)
- `DB_USERNAME` and `DB_PASSWORD` (default username is `postgres`)
- `JWT_SECRET`: Base64-encoded random key containing at least 32 bytes
- `ADMIN_EMAIL`, `ADMIN_PASSWORD`, `ADMIN_FIRST_NAME`, `ADMIN_LAST_NAME` to
  create the initial administrator (optional; set all four together)

Run the API from this directory with `mvn spring-boot:run`. The React client
expects it at `http://localhost:8080`; set `VITE_API_URL` in the web app to
change that address.

Registration: `POST /api/auth/register`. Login: `POST /api/auth/login`.

## Reader book features

All reader endpoints require a reader JWT. Reading status is stored per
reader/book pair in PostgreSQL; a book without a saved status is shown as
`A_LIRE` by the client.

- `GET /api/lecteurs/me/statuts-lecture` returns the connected reader's saved
  statuses.
- `PUT /api/lecteurs/me/livres/{livreId}/statut-lecture` accepts
  `{"statut":"A_LIRE"}`, `{"statut":"EN_COURS"}`, or
  `{"statut":"TERMINE"}` and creates or updates that reader's status.
- Only validated books can receive a reading status.
