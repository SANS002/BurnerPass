# BurnerPass 🔥

**Self-destructing secret sharing application built with Django REST Framework and Flutter.**

[![Live App](https://img.shields.io/badge/Live%20App-BurnerPass-orange)](https://burnerpass.web.app/)
[![Backend](https://img.shields.io/badge/Backend-Django%20REST-green)](https://burner-pass.vercel.app/)

BurnerPass is an ephemeral secret-sharing application that allows users to share sensitive information through a single-use access flow.

Instead of leaving API keys, temporary passwords, SSH tokens, or recovery codes in chat histories and email threads, BurnerPass encrypts secrets before storing them and makes them available for a limited time. Once successfully consumed, a secret cannot be retrieved again through the API.

**Live application:** https://burnerpass.web.app/
 
---

## Screenshots

<table>   <tr>     <td align="center">       <img src="screenshots/home.jpeg" width="420" alt="BurnerPass Home"/>       <br/>       <b>Home Screen</b>     </td>     <td align="center">       <img src="screenshots/create.jpeg" width="420" alt="Create Secret"/>       <br/>       <b>Create Secret</b>     </td>   </tr>   <tr>     <td align="center">       <img src="screenshots/try_reveal.jpeg" width="420" alt="Try Reveal"/>       <br/>       <b>Try Reveal</b>     </td>     <td align="center">       <img src="screenshots/burned.jpeg" width="420" alt="Burned Secret"/>       <br/>       <b>Burned Secret</b>     </td>   </tr> </table>

---

## Features

- **Encrypted Secret Storage:** Encrypts sensitive payloads using Fernet before storing them in the database.
- **Single-Use Secret Access:** Secrets can be consumed only once through the burn endpoint.
- **Configurable Expiration:** Set a time-to-live (TTL) between 1 and 168 hours.
- **Atomic Secret Consumption:** Uses database transactions and row locking to prevent concurrent requests from successfully consuming the same secret.
- **Non-Destructive Status Check:** Check whether a secret is available without consuming it.
- **Ciphertext Clearing:** Clears the stored ciphertext after successful consumption.
- **Automated Cleanup:** Includes a Django management command to remove expired and burned records.
- **Flutter Web Interface:** Provides a user interface for creating and managing secret-sharing flows.

## Live Deployment

| Component | Platform | URL |
|---|---|---|
| Frontend | Firebase Hosting | https://burnerpass.web.app/ |
| Backend API | Vercel | https://burner-pass.vercel.app/ |
| Source Code | GitHub | https://github.com/SANS002/BurnerPass |

## System Architecture

```text
             FLUTTER WEB CLIENT
                  (Dart)
                    |
                    | REST / JSON
                    |
                    v
             DJANGO REST API
                    |
             +------+------+
             |             |
             v             v
        Fernet         PostgreSQL
      Encryption       / SQLite
             |
             v
       Encrypted Secret
          Ciphertext
```

### Secret Lifecycle

1. The sender submits a secret and expiration time.
2. The Flutter application sends the request to the Django REST API.
3. The backend encrypts the secret using Fernet.
4. The encrypted payload and metadata are stored in the database.
5. The backend generates a unique secret ID and associated links.
6. The recipient checks the secret's availability.
7. The recipient submits a burn request.
8. The backend locks the database record, decrypts the secret, clears the stored ciphertext, and marks it as burned.
9. Subsequent access attempts are rejected.

## Cryptography

BurnerPass uses the Python `cryptography` package and its Fernet implementation for symmetric authenticated encryption.

### How Fernet Works

Fernet provides:

- AES-128-CBC encryption for confidentiality.
- HMAC-SHA256 authentication to detect tampering.
- A timestamp embedded in the encrypted token.

The same Fernet key is used for encryption and decryption.

### Encryption Flow

```text
Plaintext Secret
       |
       v
Fernet Encryption
       |
       v
Encrypted Token
       |
       v
Database Storage
```

### Decryption Flow

```text
Stored Ciphertext
       |
       v
Fernet Decryption
       |
       v
Return Plaintext
       |
       v
Clear Stored Ciphertext
```

The Fernet key is loaded from an environment variable rather than hardcoded into the application.

**Security note:** If the encryption key is compromised, stored ciphertext may be decrypted. Keep the key private and never commit it to GitHub.

## Tech Stack

| Component | Technology |
|---|---|
| Backend | Python, Django |
| API | Django REST Framework |
| Cryptography | Fernet |
| Database | PostgreSQL, SQLite |
| Frontend | Flutter, Dart |
| State Management | Provider |
| API Communication | HTTP, JSON |
| Frontend Hosting | Firebase Hosting |
| Backend Hosting | Vercel |
| Version Control | Git, GitHub |

## API Reference

Base URL:

```text
https://burner-pass.vercel.app/api/v1
```

### 1. Create a Secret

**Endpoint**

```http
POST /secrets/create/
```

**Request**

```json
{
  "secret_text": "example-sensitive-value",
  "ttl_hours": 24
}
```

`ttl_hours` is optional. The default is 24 hours, with a supported range of 1–168 hours.

**Response — 201 Created**

```json
{
  "secret_id": "550e8400-e29b-41d4-a716-446655440000",
  "burn_url": "https://burner-pass.vercel.app/api/v1/secrets/550e8400-e29b-41d4-a716-446655440000/burn/",
  "deep_link": "burnerpass://burn?url=...",
  "expires_at": "2026-12-14T15:42:33.711610Z",
  "message": "secret encrypted and stored"
}
```

The example ID and expiration are illustrative. The API generates these values.

### 2. Check Secret Status

Checks whether a secret is available without consuming it.

**Endpoint**

```http
GET /secrets/<secret_id>/status/
```

**Example response**

```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "is_accessible": true,
  "expires_at": "2026-12-15T15:42:33Z"
}
```

Returns `410 Gone` if the secret has expired or has already been burned.

### 3. Burn and Reveal a Secret

Consumes the secret and returns its plaintext value.

**Endpoint**

```http
POST /secrets/<secret_id>/burn/
```

**Example response**

```json
{
  "secret_text": "example-sensitive-value",
  "detail": "Secret revealed and permanently destroyed."
}
```

Returns `410 Gone` if the secret has expired or has already been consumed.

## Installation and Setup

### 1. Clone the Repository

```bash
git clone https://github.com/SANS002/BurnerPass.git
cd BurnerPass
```

### 2. Backend Setup

Navigate to the backend directory:

```bash
cd backend
```

Create a virtual environment:

**Windows**

```powershell
python -m venv venv
venv\Scripts\activate
```

**Linux / macOS**

```bash
python3 -m venv venv
source venv/bin/activate
```

Install dependencies:

```bash
pip install -r requirements.txt
```

### 3. Configure Environment Variables

Generate a Fernet key:

```bash
python -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())"
```

Configure the required environment variables in your local `.env` file:

```env
DJANGO_SECRET_KEY=your-django-secret-key
FERNET_SECRET_KEY=your-generated-fernet-key
```

Never commit your `.env` file or encryption key to GitHub.

### 4. Apply Database Migrations

```bash
python manage.py migrate
```

### 5. Start the Backend

```bash
python manage.py runserver
```

The local API will be available at:

```text
http://127.0.0.1:8000/
```

### 6. Flutter Frontend Setup

Open another terminal and navigate to the Flutter project:

```bash
cd frontend/burnerpass
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run -d chrome
```

Build the production web application:

```bash
flutter build web --release
```

## Database Maintenance

BurnerPass includes a custom Django management command to remove expired secrets and burned records.

Run manually:

```bash
python manage.py purge_expired
```

The command can be scheduled using cron or another task scheduler.

## Security Considerations

- Secret payloads are encrypted before database storage.
- The Fernet key is stored separately from the database.
- Secret IDs are generated using UUIDs.
- Database transactions and row locking help prevent concurrent secret consumption.
- The status endpoint does not reveal the secret.
- Ciphertext is cleared after successful consumption.
- Production communication should use HTTPS.

**Important:** Clearing ciphertext from a database record does not guarantee secure physical erasure from database files, backups, logs, or memory. Production deployments should use reliable database locking, secure key management, restricted logging, rate limiting, and appropriate database access controls.

## Future Improvements

- Complete and test Flutter deep-link handling.
- Add automated tests for concurrent burn requests.
- Implement rate limiting and abuse protection.
- Improve automated expiration and cleanup scheduling.
- Add monitoring and error logging.
- Improve mobile application support.

## Author

**Santhosh K**

B.E. Computer Science and Engineering

- GitHub: https://github.com/SANS002
- Project: https://github.com/SANS002/BurnerPass
- Live App: https://burnerpass.web.app/

---

**BurnerPass — Share sensitive information. Keep it temporary.** 🔥