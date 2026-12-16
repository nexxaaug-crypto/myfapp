# MyShop

Flutter e-commerce demo app (educational MVP).

## Setup
1. Install Flutter (stable) and Android SDK.
2. Run `flutter pub get`
3. (Optional) Add Supabase credentials to `.env` (see `.env.example`).
4. Run `flutter run`

## Supabase
- SQL schema: `supabase/schema.sql`
- If `.env` is empty, the app runs in local demo mode (local auth + seeded products).

## Build
- Debug APK: `flutter build apk --debug`
- Release AAB: `flutter build appbundle --release`
