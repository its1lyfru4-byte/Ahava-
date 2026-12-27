# Ahavia — Flutter Starter Project (Android & iOS)

Exclusive, verified community app for **divorced**, **awaiting divorce**, and **widowed** individuals.

## Quick Start
1. Install [Flutter](https://docs.flutter.dev/get-started/install) (`>= 3.3.0`).
2. Create native Android/iOS folders inside this directory:
   ```bash
   flutter create . --org com.ahavia.app --project-name ahavia
   ```
3. Run on Android Emulator, iOS Simulator, or physical phone:
   ```bash
   flutter pub get
   flutter run
   ```

## Included Screens
- `lib/screens/welcome_screen.dart` — Ahavia welcome screen with **EN / தமிழ்** toggle
- `lib/screens/auth_otp_screen.dart` — Email + 6-digit OTP authentication
- `lib/screens/status_select_screen.dart` — Divorced / Awaiting Divorce / Widowed selector
- `lib/screens/verification_flow_screen.dart` — Masked Aadhaar e-KYC, Live Selfie liveness, Divorce CNR / Death Certificate check
- `lib/screens/home_shell.dart` — Discover, Matches, Messages, and Trust navigation shell

## Production Integration Checklist (India)
- **Email & OTP**: Connect `AuthVerificationService` to **Supabase Auth** or **Firebase Auth**.
- **Aadhaar + Selfie Liveness**: Integrate a licensed **DigiLocker / UIDAI Offline e-KYC** provider (e.g., IDfy, HyperVerge, Setu, Signzy). Never store raw 12-digit Aadhaar numbers.
- **Divorce CNR & Death Certificate**: Cross-check eCourts public CNR status + encrypted manual review queue for CRS death certificates, auto-purging raw PDFs after verification.
- **Privacy & Security**: Follow India's **DPDP Act 2023**, enable screenshot prevention (`FLAG_SECURE` on Android, secure screen overlay on iOS), and encrypt documents at rest (AES-256).
