# ENICare Mobile App (`Generasi_Emas`)

<p align="center">
  <img src="assets/icon.png" alt="ENICare Logo" width="96" />
</p>

<p align="center">
  <strong><em>Empowering Neonatal Integrated Care — Model I-FINC</em></strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter&logoColor=white" alt="Flutter 3.50.1" />
  <img src="https://img.shields.io/badge/Dart-3.14.0-0175C2?logo=dart&logoColor=white" alt="Dart 3.14.0" />
  <img src="https://img.shields.io/badge/AGP-9.3.1-3DDC84?logo=android&logoColor=white" alt="AGP 9.3.1" />
  <img src="https://img.shields.io/badge/Gradle-9.5.0-02303A?logo=gradle&logoColor=white" alt="Gradle 9.5.0" />
  <img src="https://img.shields.io/badge/Android-compileSdk%2037-3DDC84" alt="compileSdk 37" />
  <img src="https://img.shields.io/badge/License-Academic%20%26%20Clinical-10B981" alt="License" />
</p>

**ENICare** (`com.enicare.app`) is the Flutter Android/iOS client for **Model I-FINC** (*Indonesian Family Integrated Neonatal Care*), empowering mothers, fathers, guests, and neonatal nurses to collaborate in daily NICU care. Designed for accessibility at maximum system font sizes and resilient offline hospital connectivity, it connects seamlessly with the `generasi_emas_api` backend.

> **Sibling Docs:** See [Workspace Overview (`../README.md`)](../README.md) and [Backend & Admin Portal (`../generasi_emas_api/README.md`)](../generasi_emas_api/README.md).

---

## 2. Table of Contents

1. [Title and Introduction](#enicare-mobile-app-generasi_emas)
2. [Table of Contents](#2-table-of-contents)
3. [About](#3-about)
4. [Features](#4-features)
5. [Tech Stack](#5-tech-stack)
6. [Architecture](#6-architecture)
7. [Project Structure](#7-project-structure)
8. [Getting Started](#8-getting-started)
9. [Configuration](#9-configuration)
10. [Security](#10-security)
11. [How to Contribute?](#11-how-to-contribute)
12. [What's Next?](#12-whats-next)
13. [License](#13-license)
14. [Acknowledgements](#14-acknowledgements)
15. [Author](#15-author)

---

## 3. About

Parents with preterm or critically ill newborns in the NICU often face anxiety, fragmented schedules, and limited visibility into baby milestones. **ENICare** implements **Model I-FINC** by pairing educational resources (videos, interactive flipbook modules, peer-reviewed references) with structured daily participation tools (**Logbook Ibu**, **Jurnal Bayi**, **Jadwal Aktivitas Ibu di NICU**) and clinical nurse supervision—supporting **Mode Tamu (Guest)**, **Ibu**, **Ayah**, and **Perawat**.

---

## 4. Features

- **Accessibility, Dialogs & Adaptive Chrome:** Unclamped dynamic OS font scaling across all screens using `Flexible`, `Expanded`, `Wrap`, `ResponsiveActionButtonBar`, and `SingleChildScrollView`; unified modal dialogs (`showAppInfoDialog`, `showAppConfirmDialog`, `showAppActionDialog`, `showGuestGateDialog` in `common.dart`); consistent dark-icon `kLightSystemUiOverlayStyle` status bars; unified `EnicarePickerField` / `showEnicareOptionSheet` / `showEnicareDatePicker` pickers; shared `DocumentWebViewCanvas` & `EnicareReaderSectionFrame`; `48x48 dp` minimum touch targets; and `SafeArea`-protected screens & bottom sheets (`useSafeArea: true`).
- **Start Page Guides, Friendly Onboarding & Community:** Concise, calming Indonesian greeting on Start & Home (`"Halo, Ayah & Ibu"` / `"Buka Panduan"`), reordered Patient Home (`Hero` → `Aktivitas NICU Saat Ini` → `Aksi Cepat 2×2` → `Ringkasan Si Kecil` → `Edukasi & Berita Hari Ini` → `WhatsAppGroupCard`), learning-first 2×2 Home grid (`Video`, `Modul`, `Kuis`, and **`Evaluasi & Referensi`** folder grouping Pre-Test, Post-Test, and Referensi), **Panduan Registrasi & Aplikasi** (video/PDF external & Google Drive links), and a dedicated **WhatsApp Group** card with an Admin-editable CTA button label.
- **Offline Material Downloads:** App-private download manager (`path_provider` + `open_filex` for PDFs and local `video_player`/`chewie` playback for MP4 videos) supporting Google Drive files and optional Admin-provided `downloadUrl` backups for YouTube, DOI, and `flipbookpdf.net` resources.
- **Pending Admin Verification & Forgot Password (`Hubungi Admin`):** Registration supports Admin manual approval (`REGISTRATION_VERIFICATION_MODE=admin`), guiding parents to explore educational content in **Mode Tamu** while awaiting approval. Forgot Password defaults to a **Hubungi Admin via WhatsApp** flow (`ENABLE_PASSWORD_RESET_OTP=false`) using active public contacts with a pre-filled reset message while keeping the OTP reset screen intact behind a compile-time flag.
- **Mode Tamu (Guest Access):** Instant unauthenticated access to `Video`, `Modul`, `Referensi` (inside `Evaluasi & Referensi`), Banner Carousel links, `Minimal Guest Profile`, app version footer on Start/Profile, explicit exit buttons back to Start (`Keluar dari Mode Tamu`), and interactive gate modals guiding users to login/register for clinical features.
- **Clinical Care Workflows (Ibu & Ayah):**
  - 14-slot hourly **Jadwal Aktivitas Ibu di NICU** (`06.00–06.00` WIB) with real-time `"Sedang Berlangsung"` highlight on Patient Home, Nurse Home & `GuidePage`.
  - 14-day **Logbook Ibu** with Admin-configurable dynamic maternal activity checklists, nurse accompaniment records (blue accent cue), and 14-day FINC date window cues in the calendar picker.
  - **Jurnal Bayi (Model "Jurnal Harian"):** Displays today's full journal card with `<` / `>` stepping per calendar day (easy to fill missed days; no floating `+` button), inline `Filter Bulan/Tahun` & `Kalender` toggles in the page body (shared `journal_filter_widgets.dart`), and clean AppBar.
  - **Infant Growth Analytics:** WHO Z-Score Weight/Length/Head Circumference curves with `0 kg` ELBW/BBLR floor, **Berat Saat Lahir (`BBL`)** baseline marker at Month 0, preterm/BBLR clinical disclaimer banner, and offline read-through caching.
  - **Unlimited Dynamic Evaluations (Pre-Test, Post-Test & Kuis):** CMS-driven dynamic slots for Pre-Test, Post-Test (both paired rounds and standalone forms), and Patient Quizzes with automatic `POST /api/forms/sync-me` score refresh upon closing `InAppViewerPage`.
  - **Partner Linking & Account Security:** WhatsApp-verified read-only Father monitoring linked via maternal approval, plus direct in-app **Ubah Kata Sandi** (`POST /api/me/change-password`) enforcing the 5-rule registration password policy without requiring OTP.
- **Clinical Nurse Dashboard (`Perawat`):** Emerald gradient Hero Greeting Card matching Patient Home, **`Aktivitas NICU Saat Ini`** schedule banner, bottom **Pengaturan Akun** section (`Ubah Kata Sandi` & `Keluar` — clean AppBar), Admin-managed salutation (`Ns.`, `Dr.`, `Bd.`, or omitted when empty), patient claiming (`Pasien Binaan`), growth curve clinical validation & notes, adaptive proportional 4-tab `TabBar` on `PatientDetailPage`, read-only **Jurnal Bayi** stepping across recorded entries only with the exact same shared filter & calendar UI as Patient, per-patient score sync (`?patientId=`), dynamic Admin-only `Kuis Perawat`, and team Brainstorming view.
- **Dynamic Daily Reminders:** `flutter_local_notifications` scheduled daily in WIB synced dynamically with server `NOTIF_SCHEDULES_JSON` and gated by `User.notificationsEnabled`, paired with idempotent FCM listener lifecycle management.

---

## 5. Tech Stack

| Component | Package / Tool | Version |
| :--- | :--- | :--- |
| Framework & Language | Flutter / Dart SDK | `3.50.1` / `3.14.0` (`>=3.5.0 <4.0.0`) |
| Android Toolchain | AGP / Gradle / Kotlin / JDK | `9.3.1` / `9.5.0` / `2.4.20` / Java `17` |
| HTTP & Connectivity | `http`, `connectivity_plus` | `^1.2.2`, `^7.0.0` |
| Persistence & Security | `flutter_secure_storage`, `shared_preferences` | `^11.2.0`, `^2.5.3` |
| Media & WebView | `webview_flutter`, `webview_flutter_android`, `video_player`, `chewie`, `path_provider`, `open_filex`, `url_launcher` | Latest pub-resolved versions in `pubspec.lock` |
| Push & Scheduling | `firebase_core`, `firebase_messaging`, `flutter_local_notifications` *(uses transitive `timezone`)* | `^5.1.0`, `^17.0.1`, `^23.0.1` |
| Metadata & UI | `package_info_plus`, `intl`, `material_ui`, `cupertino_ui`, `flutter_localizations` | Latest pub-resolved versions in `pubspec.lock` |

---

## 6. Architecture

```mermaid
flowchart LR
  UI["Flutter UI Layer (lib/pages & lib/shells)"] -->|"Service Calls"| API["ApiClient (lib/services/api_client.dart)"]
  UI -->|"Local Cache & Auth"| Store["Storage + Prefs (lib/core/storage.dart)"]
  UI -->|"Local Daily Alarms"| LocalNotif["FcmService (lib/services/fcm_service.dart)"]
  API -->|"HTTPS + Bearer JWT"| Backend["generasi_emas_api (Express 5 on Vercel)"]
  Backend --> DB["Supabase PostgreSQL 17 (RLS Protected)"]
  Backend --> Sheets["Google Sheets Score Sync"]
  Backend -->|"Optional Push"| FCM["Firebase Cloud Messaging (Flag-Controlled)"]
  Backend -->|"Sync Schedules"| LocalNotif
```

---

## 7. Project Structure

```text
Generasi_Emas/
|-- android/                             # com.enicare.app, compileSdk 37, R8 shrinking, fail-fast release signing
|-- ios/                                 # iOS runner (desktop & web scaffolding removed)
|-- assets/
|   |-- icon.png                         # App launcher & clinical header mark
|   `-- icons/                           # Menu shortcut icons (modul, video, quiz, pre-test, post-test, referensi)
|-- lib/
|   |-- main.dart, app.dart, routes.dart # App init, Material 3 ThemeData, route table
|   |-- firebase_options.dart            # Firebase platform options
|   |-- core/                            # age_calculator, constants, date_formatter, form_slot_utils,
|   |                                    # link_utils, logbook_options, maternal_guide_data, partner_sync,
|   |                                    # pdf_helper, storage, weight_formatter, youtube_helper
|   |-- services/                        # api_client.dart, fcm_service.dart, offline_media_service.dart
|   |-- shells/                          # patient_shell.dart
|   |-- widgets/                         # common.dart (incl. LoadingOverlay & unified dialogs),
|   |                                    # document_webview_reader.dart, growth_chart.dart, in_app_viewer_page.dart,
|   |                                    # journal_filter_widgets.dart, logbook_activity_widgets.dart,
|   |                                    # offline_download_bar.dart, whatsapp_group_card.dart
|   |-- pages/                           # Patient, Guest, Auth, Consent, App Guide, Evaluasi & Referensi, Logbook, Journal, Growth, Evaluations
|   `-- pages/nurse/                     # home_nurse_page, nurse_agg_page, patient_detail_page,
|                                        # nurse_assign_patient_page, quiz_nurse_page, brainstorming_nurse_page
`-- test/
    |-- weight_formatter_test.dart       # Unit tests for weights, nurse salutations, scores, NICU active slot
    |-- form_slot_utils_test.dart        # Dynamic Pre-Test, Post-Test, Patient Quiz & Nurse Quiz slot tests
    `-- logbook_options_test.dart        # Dynamic logbook options, nurse cue & playable video URL tests
```

---

## 8. Getting Started

### Prerequisites
- Flutter `3.50.1+` (`flutter doctor`)
- Android Studio / Android SDK (`compileSdk 37`, JDK 17)
- Running instance of `generasi_emas_api`

### Local Development
```bash
cd Generasi_Emas
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:4000 --dart-define=APP_ENV=development
```

### Release Builds (Android)
Release builds enable **R8 code shrinking & obfuscation** (`minifyEnabled true`, `shrinkResources true`) and **fail fast** if `android/key.properties` is missing (preventing accidental debug-signed release artifacts).

1. Ensure `android/key.properties` is populated with your upload keystore credentials.
2. Build split APKs or an App Bundle and verify the signing certificate:
   ```bash
   flutter build apk --release --split-per-abi --dart-define=API_BASE_URL=<API_BASE_URL> --dart-define=APP_ENV=production
   flutter build appbundle --release --dart-define=API_BASE_URL=<API_BASE_URL> --dart-define=APP_ENV=production
   apksigner verify --print-certs build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
   ```

---

## 9. Configuration

### Compile-Time Flags (`--dart-define` / `lib/core/constants.dart`)
| Flag | Default | Description |
| :--- | :--- | :--- |
| `API_BASE_URL` | Platform loopback (`10.0.2.2:4000` / `localhost:4000`) | Base URL for REST calls (`API_BASE` supported as legacy fallback) |
| `APP_ENV` | `development` | Environment label (`development`, `staging`, or `production`) |
| `APP_NAME` | `ENI Care` | Display application name |
| `API_TIMEOUT_SECONDS` | `10` | Default HTTP timeout duration (score sync uses an explicit `25s` budget) |
| `ENABLE_FCM` | `true` | Controls FCM token sync (`local` daily reminders remain active when `false`) |
| `ENABLE_PASSWORD_RESET_OTP` | `false` | `false` shows **Hubungi Admin via WhatsApp** on Forgot Password; `true` re-enables WhatsApp OTP reset |

### Native Push Metadata (FCM v17 FID Opt-In)
`firebase_messaging` `17.x` requires explicit Installation ID opt-in metadata (already configured in this repo):
- **Android** (`android/app/src/main/AndroidManifest.xml`, directly inside `<application>`): `firebase_messaging_installation_id_enabled=true` and `com.google.firebase.messaging.default_notification_channel_id=daily_channel_id`.
- **iOS** (`ios/Runner/Info.plist`): `<key>FirebaseMessagingInstallationIdEnabled</key><true/>`.

---

## 10. Security

- **Credential Storage & Backups:** Access tokens are persisted in platform-encrypted storage via `flutter_secure_storage` with `android:allowBackup="false"` in `AndroidManifest.xml`; Guest mode explicitly skips authenticated calls until login.
- **Transport & Build Hardening:** `network_security_config.xml` enforces HTTPS (`cleartextTrafficPermitted="false"` outside local loopback), release builds enable R8 shrinking/obfuscation (`proguard-rules.pro`), and Gradle fails fast if `android/key.properties` is absent.
- **Least-Privilege Permissions:** `AndroidManifest.xml` excludes unused audio/microphone recording permissions.
- **Safe Error Surfaces:** Release builds suppress raw Dart stack traces and framework assertions inside `ErrorWidget.builder`.
- **Firebase Key Restriction:** Always restrict Android API keys in Google Cloud Console to `com.enicare.app` + release SHA fingerprints, and regenerate `firebase_options.dart` via `flutterfire configure` prior to any iOS release.

---

## 11. How to Contribute?

1. Work inside `Generasi_Emas/` as its own Git repository.
2. Reuse shared helpers in `lib/widgets/common.dart` (`enicareAppBar`, `showAppInfoDialog`, `showAppConfirmDialog`, `showGuestGateDialog`, `sheetBottomPadding`) rather than duplicating modal or AppBar chrome.
3. Verify every UI change at **maximum Android system font scale** (zero `RenderFlex overflow` tolerance).
4. Before committing, run:
   ```bash
   flutter analyze
   flutter test
   ```
   Then run `graphify update .` from the parent workspace.

---

## 12. What's Next?

- **Conditional Multi-Infant Switcher (`>1` Baby per Mother):** Lightweight `ActiveInfantStore` + pill switcher in Home, Journal, Logbook, Analytics, and Nurse Patient Detail (hidden when a mother has 1 infant).
- **Offline-First Write Queue:** Queue unsent Logbook Ibu and Baby Journal entries locally while offline (`status == 0`) and auto-sync when connectivity resumes.
- **Preterm Growth Curves:** Overlay Fenton / INTERGROWTH-21st preterm growth references alongside WHO Child Growth Standards.
- **Widget & Integration Tests:** Expand automated coverage for Guest gating modals, offline download bars, and Logbook submissions.
- **iOS Release Preparation:** Regenerate `lib/firebase_options.dart` with `com.enicare.app` bundle ID for iOS TestFlight / App Store release.

---

## 13. License

Developed for academic clinical research and hospital neonatal care delivery (**Model I-FINC**). Redistribution outside authorized research institutions requires written permission from the clinical lead.

---

## 14. Acknowledgements

- **Eni Rahmawati** & clinical NICU partners for Indonesian neonatal copywriting, Logbook/Journal protocols, and 14-slot NICU bedside schedule.
- WHO Child Growth Standards methodology and open-source Flutter plugin authors.

---

## 15. Author

**ENICare Clinical & Mobile Team** — Led by Eni Rahmawati in collaboration with the ENICare full-stack engineering contributors. See in-app **Hubungi Peneliti / Admin** for research support contact details.
