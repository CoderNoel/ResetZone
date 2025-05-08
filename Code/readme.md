# 🧠 ResetZone – MVP Source Code

This folder contains the source code for **ResetZone**, the MVP application being developed as part of COMP1100 Iteration 3.

---

## ⚙️ Tech Stack

- **Frontend:** React Native (with Expo)
- **Backend:** Firebase (Firestore, Auth)
- **Local Storage:** AsyncStorage / SecureStore
- **Deployment:** EAS Build

---

## 📁 Folder Structure

```
Code/
├── src/
│   ├── components/          # Reusable UI components
│   ├── screens/             # Screens (Home, Timer, Stats, etc.)
│   ├── services/            # Firebase and other service integrations
│   ├── utils/               # Utility functions
│   ├── assets/              # Images, icons, etc.
│   └── App.js               # Main entry point
├── firebase.js              # Firebase configuration and services
├── package.json             # Project dependencies
├── mvp_development_plan.md  # Development plan
└── README.md                # Project documentation (you are here!)
```

---

## 🚀 Setup Instructions

1. Clone the repository and navigate to the `Code/` directory:

```bash
git clone https://github.com/COMP1100-2025-s1/Wed_2pm_Team_02.git
cd Wed_2pm_Team_02/Code
```

2. Install dependencies:

```bash
npm install
```

3. Create a `.env` file for your Firebase credentials.

4. Start the app:

```bash
npx expo start
```

---

## 🛠️ Development Plan

See [`mvp_development_plan.md`](./mvp_development_plan.md) for a detailed breakdown of features and responsibilities.

---

> 📌 This README will be updated as we progress through development.
