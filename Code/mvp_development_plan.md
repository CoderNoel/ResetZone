# Technical Development Plan for ResetZone MVP 

> ***(Draft)*** - This document will be further updated later on as the work progresses.

## Overview
This document provides a detailed technical guide for building the ResetZone MVP. It focuses on the coding and implementation aspects, ensuring that by following these steps, the team will have a functional MVP that aligns with the project's goals. The plan is structured to cover everything from setting up the development environment to implementing core features and deploying the app.

---

## 1. Development Environment Setup

### **Frontend**
- **Framework:** React Native (Expo for rapid development and cross-platform compatibility).
- **Steps:**
  1. Install Node.js (LTS version).
  2. Install Expo CLI globally: `npm install -g expo-cli`.
  3. Initialize the project: `expo init ResetZone` (choose a blank template).
  4. Set up a Git repository and push the initial code.

### **Backend**
- **Platform:** Firebase (Firestore for database, Authentication for user management).
- **Steps:**
  1. Create a Firebase project in the Firebase Console.
  2. Enable Firestore Database and Authentication (email/password or anonymous).
  3. Install Firebase SDK: `npm install firebase`.
  4. Configure Firebase in the project by creating a `firebase.js` file.

### **Version Control**
- Use GitHub for version control.
- Branching strategy:
  - `main` branch for stable releases.
  - Feature-specific branches (e.g., `feature/timer`, `feature/leaderboard`).

### **Tech Stack**
| Layer          | Technology                          | Notes                                   |
|----------------|-----------------------------------|-----------------------------------------|
| Frontend       | React Native (Expo)                | Cross-platform mobile app                |
| Backend        | Firebase (Firestore, Auth)         | Real-time database and authentication   |
| Local Storage  | AsyncStorage (or SecureStore)      | Caches user preferences (e.g. hobby tags) |

---

## 2. Folder Structure

Organize the project for clarity and scalability:
```
Code/
├── src/
│   ├── components/           # Reusable UI components
│   ├── screens/              # Screens (Home, Timer, Stats, etc.)
│   ├── services/             # Firebase and other service integrations
│   ├── utils/                # Utility functions
│   ├── assets/               # Images, icons, etc.
│   └── App.js                # Main entry point
├── firebase.js               # Firebase configuration and services
├── package.json              # Project dependencies
├── mvp_development_plan.md   # Development plan
└── README.md                 # Project documentation
```

---

## 3. Core Features Implementation

### **A. Timed Pause Interventions**
- **Goal:** Display a non-skippable pause screen after a set duration of app usage.
- **Steps:**
  1. Create a `Timer` component in `src/components/`.
  2. Use React Native's `useEffect` and `setInterval` to track time.
  3. Trigger a modal when the timer reaches the threshold.
  4. Store user preferences (intervals, durations) in Firestore.

### **B. Smart Unlock Tasks**
- **Goal:** Require users to complete a simple task before resuming app usage.
- **Steps:**
  1. Create a `Task` component in `src/components/`.
  2. Implement a library of tasks (e.g., breathing exercises, memory challenges).
  3. Randomly select a task and display it in the pause modal.
  4. Track task completion in Firestore for analytics.

### **C. Personalized Hobby Nudges**
- **Goal:** Suggest offline activities based on user interests.
- **Steps:**
  1. Create a `HobbyNudge` component in `src/components/`.
  2. Collect user interests during onboarding and store them in Firestore.
  3. Use a randomizer to select and display a hobby suggestion during pauses.

### **D. Stats and Leaderboards**
- **Goal:** Display usage stats and allow users to compare with others.
- **Steps:**
  1. Create `StatsScreen` and `LeaderboardScreen` in `src/screens/`.
  2. Fetch user data from Firestore and calculate weekly/daily usage.
  3. Implement group leaderboards using Firestore collections.
  4. Add privacy controls for users to opt-in/out of leaderboards.

### **E. Privacy Settings**
- **Goal:** Allow users to control what data is shared.
- **Steps:**
  1. Create a `SettingsScreen` in `src/screens/`.
  2. Add toggles for leaderboard participation and data sharing.
  3. Update Firestore rules to respect user preferences.

---

## 4. Testing and Debugging

### **Unit Testing**
- Use Jest for testing React Native components.
- Write tests for core components (Timer, Task, HobbyNudge).

### **Integration Testing**
- Test Firebase integration (data read/write, authentication).
- Use Expo Go to test the app on physical devices.

### **User Testing**
- Conduct testing sessions with a small group of students.
- Collect feedback on usability and feature effectiveness.

---

## 5. Deployment

### **Expo Deployment**
Use EAS for testing builds:
- Install EAS CLI: `npm install -g eas-cli`
- Configure EAS: `eas build:configure`
- Build preview: `npx eas build -p android` or `-p ios`
- For development: `npx expo start --dev-client`

### **Final Deployment**
- Publish the app to Google Play Store and Apple App Store:
  1. Eject from Expo if needed: `expo eject`.
  2. Follow platform-specific guidelines for app submission.

---

## 6. Collaboration Workflow

- **Task Management:** Use Trello or GitHub Projects to track progress.
- **Code Reviews:** Require pull requests for all feature branches.
- **Daily Standups:** Use Microsoft Teams for quick updates.

---

## Notes
- Focus on delivering a functional MVP with the core features.
- Use feedback from user testing to refine the app.
- Prioritize simplicity and usability in all features.
- Discuss and finalize development timeline (weekly breakdown) with the team in upcoming meetings.