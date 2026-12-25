
# Perpus Dupat Mobile App (Student)

> **Status: Experimental / Under Active Development**
> This project is an early experimental Flutter Android client for the **Perpus Dupat** school library system. Features, API contracts, and UI layouts are still evolving and **not yet intended for production use**. Expect breaking changes and rough edges while development is ongoing.

A Flutter Android application for students (`murid`) to browse the Perpus Dupat library catalog, manage a borrow cart, submit loan requests, track receipts (including cancellation and extension requests), and view visit history via the Perpus Dupat Laravel REST API (`/api/v1`).

---

## Features (Current MVP)

- **Student Authentication** — Login (NISN or email) and self-registration powered by Laravel Sanctum tokens stored securely with `flutter_secure_storage`.
- **Dashboard** — Summary counts for active loans, pending counter pickup, completed loans, total visits, recent receipts, and recommended books.
- **Book Catalog & Detail** — Search by title/author/ISBN/rack, filter by category or availability, view full details (cover, publisher, pages, rack location, synopsis, stock).
- **Local Borrow Cart & Checkout** — Persisted on device via `shared_preferences` (max 5 unique titles per request) and submitted in a single checkout API call.
- **Loan Receipts** — Track receipt status (`Menunggu`, `Dipinjam`, `Dikembalikan`, `Ditolak/Batal`), cancel pending requests, and request one-time extensions before the due date.
- **Visit History** — View personal library visit logs.
- **Configurable API Server URL** — Set via `--dart-define=API_URL=...` at build/run time, or override at runtime from the Login or Profile screen for LAN testing.

---

## Prerequisites

- **Flutter SDK** (`3.x`, tested with `3.50.4` stable)
- **Android SDK** & emulator (or a physical Android phone with USB debugging enabled)
- **Perpus Dupat Laravel Backend** running with the `/api/v1` student API endpoints
- **Git**

Verify your Flutter environment first:

```powershell
flutter --version
flutter doctor
```

---

## Step-by-Step Installation

### 1. Start the Perpus Dupat Backend API

This app requires the companion Laravel backend (`perpusdupat`) to be running and migrated:

```powershell
cd C:\Coding\perpusdupat

# Install dependencies (first time only)
composer install

# Run database migrations (ensures latest schema)
php artisan migrate

# Optional: seed demo data (first time / fresh database only)
php artisan db:seed

# Start the server (use --host=0.0.0.0 so physical phones on the same Wi-Fi can reach it)
php artisan serve --host=0.0.0.0 --port=8000
```

> Make sure your backend includes the `/api/v1/auth/*`, `/api/v1/dashboard`, `/api/v1/books`, `/api/v1/loan-receipts`, and `/api/v1/visits` routes.

---

### 2. Clone the Mobile App Repository

```powershell
git clone https://github.com/AthaaFW/perpusdupat_mobile_app.git
cd perpusdupat_mobile_app
```

---

### 3. Install Flutter Dependencies

```powershell
flutter pub get
```

---

### 4. Configure the API Base URL

By default, the app connects to:

```text
http://10.0.2.2:8000
```

This address works automatically on the **Android Emulator** (`10.0.2.2` maps to your PC's `localhost`).

Choose the option that matches your setup:

- **Android Emulator:** No extra configuration needed.
- **Physical Android Phone (same Wi-Fi/LAN):**
  1. Find your PC's local IP address (e.g., `ipconfig` → IPv4 Address like `192.168.1.10`).
  2. Pass it when running the app:
     ```powershell
     flutter run --dart-define=API_URL=http://192.168.1.10:8000
     ```
  3. **Or** change it directly inside the app: tap the **server icon** on the Login screen (or **Alamat Server API** on the Profile screen).

> Cleartext HTTP traffic (`android:usesCleartextTraffic="true"`) is enabled in `android/app/src/main/AndroidManifest.xml` for local development. Switch to HTTPS before any real-world deployment.

---

### 5. Run the App

List connected devices/emulators:

```powershell
flutter devices
```

Launch the app:

```powershell
flutter run
```

_(If your PC blocks incoming connections to port `8000`, allow port `8000` on your Private network in Windows Firewall.)_

---

### 6. Demo Student Login

If the backend was seeded with `DatabaseSeeder`, you can sign in with:

- **NISN:** `2024101`
- **Password:** `password`

Or tap **Daftar Akun Siswa** to register a new student account.

---

## Useful Commands

```powershell
# Static analysis
flutter analyze

# Run unit tests
flutter test

# Build a debug APK
flutter build apk --debug
```

---

## Project Structure

```text
lib/
├── core/         # API client, config, Material 3 theme, Indonesian formatters
├── models/       # User, Category, Book, LoanReceipt, Visit, DashboardData
├── providers/    # AuthProvider (Sanctum + server URL), CartProvider (local cart)
├── widgets/      # Reusable BookCover, StatusBadge, ServerUrlDialog
└── screens/      # Auth, Dashboard, Catalog, Detail, Cart, Receipts, Visits, Profile
```

---

## License

See [LICENSE](LICENSE) for details.
