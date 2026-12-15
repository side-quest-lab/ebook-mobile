# ebook_mobile

Flutter client for E-Library. The app opens a 4-tab library (`Home`, `Browse`, `My Library`, `Profile`) with book discovery and details, and keeps the account flow reachable from `Profile` (set `bypassAuth: false` on `MainApp` to start on onboarding).

Start the API on port 8000, then run `flutter run`. Debug builds default to `10.0.2.2:8000` on the Android emulator and `localhost:8000` on the iOS simulator. For a physical device or deployment, pass an API origin with `--dart-define=API_BASE_URL=https://your-api.example`. Non-debug builds require HTTPS.

Set the backend’s `AUTH_LINKS_MOBILE_SCHEME=elibrary://` for mobile password resets and configure `AUTH_LINKS_WEB_URL` for email verification. Verification links can also be pasted into the app. The backend needs an email transport for delivery. Auth sessions are held in memory and end when the app process exits.
