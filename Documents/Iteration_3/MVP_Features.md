# ResetZone - MVP Feature Specification

**ResetZone** is a cross-platform Flutter mobile application that helps university students develop healthier screen habits through gentle, customizable behavioral interventions and optional social accountability features.

---

## 📋 Core Features

### 1. **Contextual Timed Pause Interventions**
**What it does:** Interrupts app usage with customizable pause screens to break mindless scrolling patterns.

**Implementation:**
- Non-skippable pause screens after user-configurable intervals (10-30 minutes)
- Three preset modes:
  - **Study Mode:** 15-minute intervals with focus prompts
  - **Chill Mode:** 30-minute intervals with relaxation suggestions  
  - **Sleep Mode:** 20-minute intervals with wind-down activities
- 4-7-8 breathing exercise during pauses
- Users can adjust timing and duration

---

### 2. **Smart Unlock Tasks**
**What it does:** Requires brief tasks before accessing social media apps to reduce impulsive usage.

**Implementation:**
- Pre-app checkpoint with rotating tasks: breathing exercises, simple math, word puzzles
- Hold-to-pause functionality for reading prompts at user pace
- Tasks rotate based on user preferences
- Users can skip after completing task

---

### 3. **Personalized Hobby Nudges**
**What it does:** Suggests offline activities during breaks based on user interests.

**Implementation:**
- Interest tagging system (Creative, Physical, Mental, Relaxing)
- Default hobby library with 50+ suggestions
- Users can add custom hobbies with time estimates
- Brief, actionable prompts (5-20 minute activities)
- Suggestions appear during pause screens

---

### 4. **Usage Analytics Dashboard**
**What it does:** Shows categorized screen time data without shame-inducing total numbers.

**Implementation:**
- Automatic app categorization: Social, Educational, Productivity
- Visual charts separating productive vs entertainment time
- Daily/weekly trend views
- Goal progress tracking by category
- Sample data pre-loaded for demonstration

---

### 5. **Private Friend Leaderboards**
**What it does:** Enables small group challenges for accountability without public pressure.

**Implementation:**
- Users create multiple private groups (Study Squad, Family, etc.)
- Leaderboard shows rankings within each group only
- Visual badges for performance (top, middle, needs support)
- One-tap invite/mute controls
- Sample friend data and groups pre-loaded

---

### 6. **Social Support Messaging**
**What it does:** Allows friends to send encouragement messages during difficult periods.

**Implementation:**
- Contextual message prompts when friends struggle
- Pre-written supportive message templates
- In-app notification system
- Focus on encouragement rather than competition
- Sample conversations pre-loaded

---

### 7. **App-Specific Goal Setting**
**What it does:** Allows different time limits for different app categories instead of blanket restrictions.

**Implementation:**
- Separate goals for Social/Educational/Productivity apps
- Intelligent app classification with manual override
- Weekend vs weekday goal variations
- Streak tracking with gentle reset options
- Sample goals and progress data included

---

### 8. **Public Leaderboards (Optional)**
**What it does:** Provides broader competition for users who want it, with full privacy controls.

**Implementation:**
- Local/State/Global ranking tiers
- Explicit opt-in with privacy settings
- Pseudonym options for anonymity
- Easy exit with data removal
- Sample regional data for demonstration

---

## 🛠 Technical Implementation

- **Platform:** Flutter (iOS/Android)
- **Data:** Local storage with SharedPreferences (sample data pre-loaded)
- **State Management:** Provider pattern
- **Key Packages:** usage_stats, fl_chart, table_calendar, permission_handler
- **No Backend:** All features work with local sample data for MVP demonstration

---

## 📱 User Flow

1. **Onboarding:** Interest selection, goal setting, privacy preferences
2. **Daily Use:** Smart unlock tasks → app usage → pause interventions → hobby suggestions
3. **Social:** Optional leaderboard participation and friend messaging
4. **Analytics:** Review categorized usage data and goal progress

The MVP demonstrates all features with realistic sample data to validate the user experience and feature effectiveness. 