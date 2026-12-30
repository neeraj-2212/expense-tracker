# TrackEasier — Expense & Budget Tracker (Flutter + Firebase)

An Android/cross-platform personal budget and expense tracker built with **Flutter (Dart)** and **Firebase Cloud Firestore**.

## Features & Tech Highlights

- **Cloud Sync** — Powered by `firebase_core` and `cloud_firestore`.
- **Interactive Analytics** — Spending visuals built with `fl_chart`.
- **Custom Categories** — Color-coded categories via `flutter_colorpicker`.
- **Polished UX** — Smooth animations with `lottie` and localized date/currency formatting with `intl`.
- **Custom App Branding** — Configured via `flutter_launcher_icons`.

## Dependencies (`pubspec.yaml`)

- **SDK:** Dart `^3.10.1` / Flutter
- `firebase_core`, `cloud_firestore`
- `fl_chart`
- `lottie`
- `flutter_colorpicker`
- `intl`

## Project Structure

```text
expense-tracker/
├── android/
├── assets/
├── web/
├── firebase.json
├── pubspec.yaml
└── lib/
    ├── main.dart
    ├── app.dart
    ├── app_view.dart
    ├── firebase_options.dart
    ├── data/
    └── screens/
```

## Getting Started

```bash
git clone https://github.com/neeraj-2212/expense-tracker.git
cd expense-tracker

flutter pub get
flutter run
```

*(Ensure your own Firebase project config is connected via `firebase_options.dart` / `flutterfire configure` before running against your database.)*

---

*Built by [Neeraj Suhanda](https://github.com/neeraj-2212). Need a custom Flutter + Firebase app? Message on [WhatsApp](https://wa.me/919328310668).*
