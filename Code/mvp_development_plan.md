# Technical Development Plan for ResetZone MVP  

> **Updated (Flutter Pivot) – May 2025**

---

## 0. Why the Pivot?

| | Original | New |
|---|---|---|
| **Frontend** | ~~React Native (Expo)~~ | **Flutter 3.x** |
| **Build / CI** | ~~EAS & Metro bundler~~ | `flutter build` (Android & iOS) |
| **Native APIs** | Limited without ejecting | Direct via Flutter plugins |
| **Tutor Feedback** | *"Expo is fine, but you'll iterate faster in Flutter"* | ✅ Adopted |

Flutter offers hot-reload that is truly native (no JS bridge), a richer widget set, and removes the need to juggle node modules / platform eject steps.

---

## 1. Development Environment

1. Install the Flutter SDK ≥ 3.19.  
   `brew install --cask flutter`
2. Enable Flutter extensions in VS Code or Android Studio.  
3. From `Code/` run `flutter pub get`.
4. Attach an emulator or device → `flutter run`.

> ℹ️  During user-testing we will **stay on stable channel** to avoid SDK churn.

---

## 2. Repository Layout (Flutter)

```text
Code/
├── lib/
│   ├── models/            # Domain models (AppUsage, User…)
│   ├── services/          # Mock / native plug-ins
│   ├── screens/           # UI pages (Home, Stats, Leaderboard)
│   ├── widgets/           # Smaller building-blocks
│   └── main.dart          # Entry w/ Provider + BottomNav
├── pubspec.yaml           # Dependencies
└── ... (android/, ios/ generated outside repo, ignored)
```

Legacy Expo folders have been deleted to keep the repo lean.

---

## 3. Feature Road-map

| Sprint | Feature | Details |
|-------|---------|---------|
| W8 | *Foundation* | App shell, navigation, mock screen-time service |
| W9 | *Timed Pause* | Overlay after N-minutes (Platform-specific APIs) |
| W10 | *Smart Unlock Tasks* | Breathing / memory mini-tasks before unlock |
| W11 | *Personal Hobby Nudges* | Configurable interests, local JSON |
| W12 | *Leaderboards v1* | Local mock leaderboard (no backend) |
| W13 | *Usability Polish* | Animations, accessibility, metrics collection |
| W11 | *Foundation* & *Timed Pause* | App shell, navigation, mock screen-time service **plus** overlay after N-minutes |
| W12 | *Smart Unlock Tasks*, *Hobby Nudges*, *Leaderboards* | Mini-tasks before unlock, interest-based hobby suggestions, local leaderboard & basic polish |
| W13 | *Buffer / User Testing* | Fix bugs, refine UI, gather feedback – **no new feature work** |

---

## 4. Implementation Notes

1. **Screen-time data** – For the MVP we inject mock data via `MockScreenTimeService`.  Post-MVP we can swap in the `screen_time` plugin (Android) & `ScreenTime` API (iOS).
2. **State** – `ChangeNotifier` + Provider keeps the footprint tiny; we will migrate to Riverpod only if complexity grows.
3. **Testing** –  
   • Widget tests via `flutter_test`  
   • Manual testing on both OSs each Friday.
4. **Accessibility** – All tappable widgets ≥ 48 px, semantic labels added.

---

## 5. Definition of Done (MVP)

- ⏱️  Home screen shows live-updating total time + per-app listing.  
- 📊  Stats screen renders a weekly bar-chart from mock data.  
- 🏆  Leaderboard screen lists sample friends with sorted minutes.  
- 💜  UI runs 60 fps on mid-range Android & iPhone.  
- 🔄  Hot-reload works; build size < 30 MB (apk).

---

## 6. Responsibilities

| Name | Areas |
|------|-------|
| Noel | Settings Screen, Integration of Calendar and UI Design|
| Junde | Pause overlay + unlock tasks |
| Junpei | Stats visuals (fl_chart) |
| Idris | Home Screen, Integrating Daily View of App Usage and Calendar |
| Jose | Leaderboard Screen |

Weekly stand-ups every Wednesday 2 pm (studio slot).

---

## 7. Future-proofing

Although backend is out-of-scope for the MVP, folder stubs are left so Firebase or Supabase services can drop in with minimal refactor.

---

*End of document.*