# ResetZone Flutter App

A cross-platform mobile application helping university students develop healthier screen habits through gentle behavioral interventions and social accountability features.

**Built with Flutter 3.7+ for Android and iOS**

---

## 🚀 Quick Start

```bash
# Install dependencies
flutter pub get

# Run on connected device/simulator
flutter run

# For development with hot reload
flutter run --debug
```

---

## 📱 App Features

### **Core Interventions**
- **Contextual Pause Screens** - Customizable interruptions (Study/Chill/Sleep modes)
- **Smart Unlock Tasks** - Breathing exercises and mini-games before app access
- **Hobby Nudges** - Personalized offline activity suggestions during breaks

### **Analytics & Social**
- **Categorized Usage Tracking** - Social vs Educational vs Productivity time
- **Private Friend Leaderboards** - Small group challenges with encouragement messaging
- **Goal Setting by App Category** - Realistic limits that recognize "not all screen time is equal"

### **User Experience**
- **Comprehensive Onboarding** - Interest selection and preference setup
- **Calendar Integration** - Event management with productivity time blocks
- **Profile Customization** - Personalized settings and hobby preferences

---

## 🛠 Technical Implementation

### **Key Dependencies**
```yaml
dependencies:
  flutter: sdk: flutter
  provider: ^6.1.1              # State management
  fl_chart: ^0.66.0             # Usage analytics charts
  table_calendar: ^3.0.9        # Calendar integration
  usage_stats: ^1.3.1           # Android screen time data
  shared_preferences: ^2.2.2    # Local data persistence
  lottie: ^2.7.0                # Animations
  google_fonts: ^6.1.0          # Typography
```

### **Architecture**
- **State Management:** Provider pattern for reactive UI
- **Data Persistence:** SharedPreferences for local storage
- **Mock Data:** Pre-loaded sample data for MVP demonstration
- **Platform Integration:** usage_stats for Android screen time access

---

## 📁 Project Structure

```
lib/
├── main.dart                    # App entry point, navigation setup
├── models/                      # Data models (6 files)
│   ├── user.dart               # User profile and preferences
│   ├── app_usage_data.dart     # Screen time analytics
│   ├── hobby_suggestion.dart   # Activity recommendations
│   └── ...
├── screens/                     # UI screens (10 files)
│   ├── home_screen.dart        # Main dashboard with clock view
│   ├── stats_screen.dart       # Usage analytics and insights
│   ├── leaderboard_screen.dart # Social features and competition
│   └── ...
├── services/                    # Business logic (6 files)
│   ├── app_usage_service.dart  # Screen time data management
│   ├── intervention_service.dart # Pause and unlock logic
│   └── ...
├── widgets/                     # Reusable UI components
├── theme/                       # App styling and theming
└── utils/                       # Helper functions
```

---

## 🎯 MVP Status

**✅ Feature Complete**
- All 8 core MVP features implemented
- Sample data integration for demonstration
- Cross-platform compatibility (Android primary, iOS secondary)
- User testing ready with realistic data flows

**📊 Code Metrics**
- **10 Screens** - Complete user journey from onboarding to daily usage
- **6 Services** - Comprehensive business logic for all features
- **6 Models** - Full data structure for MVP functionality
- **Sample Data** - Pre-loaded realistic user scenarios for testing

---

## 🔧 Development Notes

### **Platform Considerations**
- **Android:** Full usage_stats integration for real screen time data
- **iOS:** Limited screen time access, relies more on user input and sample data
- **Testing:** All features work with mock data for reliable demonstration

### **Sample Data Strategy**
The app includes pre-loaded sample data to demonstrate all features without requiring:
- Complex user onboarding
- Real screen time permissions
- Network connectivity
- User-generated content

This enables immediate testing and validation of the complete user experience.

---

## 🚀 Running the App

1. **Prerequisites:** Flutter SDK 3.7+, Android Studio/VS Code
2. **Device Setup:** Android device/emulator or iOS simulator
3. **Launch:** `flutter run` from this directory
4. **Testing:** Navigate through onboarding to experience all features

---

> **Project Type:** University COMP1100 MVP | **Status:** Complete with Sample Data | **Platform:** Flutter Cross-Platform
