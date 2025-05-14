# 🧠 ResetZone – MVP Source Code

**Cross-platform mobile MVP built with Flutter.**

---

## ⚙️ Tech Stack (Pivoted)

| Layer | Technology | Why? |
|-------|------------|------|
| Frontend | **Flutter 3 (Dart)** | Recommended by tutor for faster UI iteration, better native performance, and single code-base deployment to Android & iOS. |
| State Management | Provider | Lightweight, built-in to Flutter ecosystem. |
| Charts / UI | percent_indicator, fl_chart | Simple visual feedback for screen-time goals. |
| Backend | *None for MVP* | We use mock in-memory services so user tests don't depend on credentials or network. |

> 📝  We originally scoped the MVP in **React Native / Expo**. That proved slower for rapid iteration and introduced build-size constraints.  After Week 11 tutor feedback we **pivoted to Flutter**.  The old React code has been removed.

---

## 📁 Folder Structure

```text
Code/
├── lib/                 # Flutter source code
│   ├── models/          # Plain-Dart domain models
│   ├── services/        # Mock data + (future) native integrations
│   ├── screens/         # UI screens: Home, Stats, Leaderboard
│   ├── widgets/         # Re-usable widgets (rings, cards…)
│   └── main.dart        # App entry point
├── pubspec.yaml         # Flutter dependencies
├── mvp_development_plan.md
└── README.md            # (you are here!)
```

All legacy `src/`, `package.json`, Expo, and Firebase files have been deleted.

Legacy Expo files (`src/`, `package.json`, `firebase.js`) are no longer used and are excluded from builds (see .gitignore). They remain only for historical reference.

---

## 🚀 Getting Started

1. Install the Flutter SDK (≥3.19) – [Flutter docs](https://docs.flutter.dev/get-started/install).
2. Navigate to this folder and fetch packages:

   ```bash
   cd Code
   flutter pub get
   ```
3. Run the app on an attached simulator/device:

   ```bash
   flutter run
   ```
   Use hot-reload (`r`) to iterate quickly.

---

## 🛠️ Development Plan

See [`mvp_development_plan.md`](./mvp_development_plan.md) for the full breakdown of features, timeline, and responsibilities.

---

> 📌  README last updated: 2025-05-14
