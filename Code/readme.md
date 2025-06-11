# 🧠 ResetZone – MVP Source Code

**Cross-platform mobile MVP built with Flutter.**

---

## ⚙️ Tech Stack

| Layer | Technology | Why? |
|-------|------------|------|
| Frontend | **Flutter 3.7+ (Dart)** | Cross-platform development with single codebase for Android & iOS. Rapid UI iteration and native performance. |
| State Management | Provider | Lightweight, built-in to Flutter ecosystem for reactive UI updates. |
| Charts / Visualization | fl_chart, percent_indicator | Visual feedback for screen-time analytics and goal progress. |
| Calendar Integration | table_calendar | Interactive calendar for scheduling and event management. |
| Usage Analytics | usage_stats | Access to device screen time data for Android. |
| Local Storage | SharedPreferences | Persistent local data storage for user preferences and sample data. |
| Backend | *Local Sample Data* | MVP uses pre-loaded mock data for demonstration and user testing. |

---

## 📁 Project Structure

```text
Code/
├── resetzone/           # Main Flutter project
│   ├── lib/
│   │   ├── main.dart               # App entry point and navigation
│   │   ├── models/                 # Data models
│   │   │   ├── user.dart           # User profile and preferences
│   │   │   ├── app_usage_data.dart # Screen time analytics data
│   │   │   ├── hobby_suggestion.dart # Hobby nudge recommendations
│   │   │   ├── leaderboard.dart    # Social leaderboard data
│   │   │   ├── break_stats.dart    # Pause intervention analytics
│   │   │   └── calendar_event.dart # Calendar integration models
│   │   ├── screens/                # UI screens (10 screens)
│   │   │   ├── home_screen.dart          # Main dashboard with clock view
│   │   │   ├── onboarding_screen.dart    # Initial setup and preferences
│   │   │   ├── stats_screen.dart         # Usage analytics and insights
│   │   │   ├── leaderboard_screen.dart   # Social competition features
│   │   │   ├── hobby_screen.dart         # Hobby management and suggestions
│   │   │   ├── settings_screen.dart      # App configuration and preferences
│   │   │   ├── unlock_task_screen.dart   # Pre-app intervention tasks
│   │   │   ├── break_activity_screen.dart # Pause intervention with hobby nudges
│   │   │   ├── profile_edit_screen.dart  # User profile management
│   │   │   └── add_event_screen.dart     # Calendar event creation
│   │   ├── services/               # Business logic and data management
│   │   │   ├── app_usage_service.dart      # Screen time data and analytics
│   │   │   ├── user_preferences_service.dart # Settings and personalization
│   │   │   ├── leaderboard_service.dart    # Social features and friend groups
│   │   │   ├── intervention_service.dart   # Pause and unlock task logic
│   │   │   ├── overlay_timeout_service.dart # Timer and intervention triggers
│   │   │   └── calendar_service.dart       # Calendar integration and events
│   │   ├── widgets/                # Reusable UI components
│   │   ├── theme/                  # App styling and theming
│   │   └── utils/                  # Helper functions and utilities
│   ├── assets/                     # Images, animations, and sample data
│   ├── pubspec.yaml               # Flutter dependencies and configuration
│   └── README.md                  # Project-specific documentation
├── android/                       # Android platform files (unused in MVP)
├── ios/                          # iOS platform files (unused in MVP)
├── test/                         # Unit and widget tests (unused in MVP)
├── mvp_development_plan.md       # Development roadmap and feature breakdown
└── README.md                     # (this file)
```

---

## 🚀 Getting Started

1. **Install Flutter SDK** (≥3.7) – [Flutter Installation Guide](https://docs.flutter.dev/get-started/install)

2. **Navigate to the project directory:**
   ```bash
   cd Code/resetzone
   ```

3. **Install dependencies:**
   ```bash
   flutter pub get
   ```

4. **Run the app:**
   ```bash
   flutter run
   ```
   Use hot-reload (`r`) to iterate quickly during development.

---

## 🎯 MVP Features Implemented

### **Core Functionality**
- ✅ **Contextual Pause Interventions** - Study/Chill/Sleep modes with customizable timing
- ✅ **Smart Unlock Tasks** - Pre-app checkpoints with breathing exercises and mini-games  
- ✅ **Personalized Hobby Nudges** - Interest-based activity suggestions during breaks
- ✅ **Usage Analytics Dashboard** - Categorized screen time with visual charts
- ✅ **Private Friend Leaderboards** - Multiple group challenges with social support
- ✅ **App-Specific Goal Setting** - Category-based time limits for different app types

### **User Experience**
- ✅ **Onboarding Flow** - Interest selection and preference setup
- ✅ **Profile Management** - User customization and settings
- ✅ **Calendar Integration** - Event scheduling and time management
- ✅ **Sample Data** - Pre-loaded realistic data for demonstration

---

## 📱 Platform Support

- **Primary:** Android (with usage_stats integration)
- **Secondary:** iOS (limited screen time access)
- **Architecture:** Single Flutter codebase for both platforms

---

## 📚 Additional Documentation

- **[MVP Development Plan](./mvp_development_plan.md)** - Detailed feature breakdown and development timeline
- **[ResetZone Project README](./resetzone/README.md)** - Flutter project-specific information

---

> 📌 README last updated: 2025-06-12 | MVP Status: Feature Complete with Sample Data
