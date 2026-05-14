# Navigation Architecture Diagram

## 🗺️ Complete Navigation Structure

```
┌─────────────────────────────────────────────────────────────────┐
│                         MAIN APP                                │
│                      (MaterialApp.router)                       │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│                      GO ROUTER                                  │
│                   (goRouterProvider)                            │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│                    AUTH ROUTES (No Shell)                       │
├─────────────────────────────────────────────────────────────────┤
│  /splash                    → SplashScreen                      │
│  /onboarding/welcome        → WelcomeScreen                     │
│  /auth/signup               → SignupScreen                      │
│  /auth/verify-otp           → OtpScreen                         │
│  /auth/login                → LoginScreen                       │
│  /onboarding/profile        → ProfileSetupScreen                │
│  /onboarding/subjects       → SubjectSelectionScreen            │
│  /onboarding/notifications  → NotificationPermissionScreen      │
└─────────────────────────────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│                    SHELL ROUTE (AppShell)                       │
│              ┌──────────────────────────────┐                   │
│              │     SCREEN CONTENT AREA      │                   │
│              │                              │                   │
│              │    (child widget renders)    │                   │
│              │                              │                   │
│              └──────────────────────────────┘                   │
│              ┌──────────────────────────────┐                   │
│              │   BOTTOM NAVIGATION BAR      │                   │
│              │  🏠  📚  🤖  👥  👤         │                   │
│              │ Home Prac AI Comm Prof       │                   │
│              └──────────────────────────────┘                   │
└────────────────────────┬────────────────────────────────────────┘
                         │
         ┌───────────────┼───────────────┬───────────────┬────────┐
         │               │               │               │        │
         ▼               ▼               ▼               ▼        ▼
    ┌────────┐      ┌────────┐     ┌────────┐     ┌────────┐ ┌────────┐
    │  TAB 1 │      │  TAB 2 │     │  TAB 3 │     │  TAB 4 │ │  TAB 5 │
    │  HOME  │      │PRACTICE│     │AI TUTOR│     │COMMUN. │ │PROFILE │
    └────┬───┘      └────┬───┘     └────┬───┘     └────┬───┘ └────┬───┘
         │               │               │               │          │
         ▼               ▼               ▼               ▼          ▼
```

---

## 📱 Tab 1: Home (Dashboard)

```
/dashboard (DashboardScreen)
    │
    ├── /dashboard/heatmap (HeatmapScreen)
    │
    └── /dashboard/study-plan (StudyPlanScreen)
```

**Features:**
- Streak ring + XP progress
- AI coach bubble
- Daily drill card
- Deadline card
- Recent mock card
- Today's stats (4 cards)
- Quick actions (4 buttons)
- Weak topics list
- Leaderboard peek
- Recent activity feed

---

## 📚 Tab 2: Practice

```
/practice (PracticeHubScreen)
    │
    ├── /practice/mock/setup (MockSetupScreen)
    │
    ├── /practice/mock/active/:sessionId (ActiveMockScreen)
    │
    ├── /practice/mock/results/:sessionId (MockResultsScreen)
    │
    ├── /practice/mock/review/:sessionId (AnswerReviewScreen)
    │
    ├── /practice/questions (QuestionBankScreen)
    │
    ├── /practice/flashcards (FlashcardScreen)
    │
    ├── /practice/drill (DailyDrillScreen)
    │
    ├── /practice/bookmarks (BookmarksScreen)
    │
    └── /practice/history (PracticeHistoryScreen)
```

**Features:**
- Mock exam setup and execution
- Question bank with filters
- Flashcard study mode
- Daily drill challenges
- Bookmarked questions
- Practice history

---

## 🤖 Tab 3: AI Tutor

```
/ai-tutor (AITutorHomeScreen)
    │
    ├── /ai-tutor/chat (AIChatScreen)
    │
    └── /ai-tutor/proctor-results/:sessionId (AiProctorResultsScreen)
```

**Features:**
- AI chat with SSE streaming
- Question explanations
- Flashcard generation
- AI quota tracking
- Proctor results analysis

---

## 👥 Tab 4: Community

```
/community (CommunityHubScreen)
    │
    ├── /community/groups/:groupId (StudyGroupScreen)
    │
    ├── /community/forum (ForumScreen)
    │
    ├── /community/forum/:questionId (ForumQuestionScreen)
    │
    └── /community/live/:roomId (LiveRoomScreen)
```

**Features:**
- Study groups
- Discussion forum
- Live study rooms
- Peer collaboration

---

## 👤 Tab 5: Profile

```
/profile (ProfileScreen)
    │
    ├── /profile/edit (EditProfileScreen)
    │
    ├── /settings (SettingsScreen)
    │   │
    │   └── /settings/offline (OfflineManagerScreen)
    │
    ├── /leaderboard (LeaderboardScreen)
    │
    ├── /achievements (AchievementsScreen)
    │
    ├── /challenges (ChallengesScreen)
    │
    ├── /tracker (TrackerScreen)
    │   │
    │   └── /tracker/:type/:itemId (TrackerDetailScreen)
    │
    └── /subscription (SubscriptionScreen)
```

**Features:**
- Profile management
- Settings and preferences
- Leaderboard rankings
- Achievements and badges
- Challenges tracking
- Progress tracker
- Subscription management

---

## 🔐 Special Routes (Outside Shell)

```
/notifications (NotificationsScreen)
    │
    └── Accessible from dashboard app bar

/parent/:studentId (ParentDashboardScreen)
    │
    └── Separate parent access

/admin (AdminDashboardScreen)
    │
    ├── /admin/students/:studentId (AdminStudentDetailScreen)
    │
    └── /admin/setup (AdminSetupScreen)
```

---

## 🔄 Navigation Flow Examples

### Example 1: Mock Exam Flow
```
Dashboard
    ↓ (tap "Start Mock")
Practice Hub
    ↓ (tap "Mock Exam")
Mock Setup
    ↓ (tap "Start")
Active Mock
    ↓ (complete exam)
Mock Results
    ↓ (tap "Review Answers")
Answer Review
    ↓ (press back)
Mock Results
    ↓ (press back)
Practice Hub
    ↓ (press back)
Practice Hub (stays at tab root)
```

### Example 2: AI Tutor Flow
```
Dashboard
    ↓ (tap AI Tutor tab)
AI Tutor Home
    ↓ (tap "Chat with AI")
AI Chat Screen
    ↓ (ask question)
AI Chat Screen (streaming response)
    ↓ (press back)
AI Tutor Home
    ↓ (press back)
AI Tutor Home (stays at tab root)
```

### Example 3: Profile Settings Flow
```
Dashboard
    ↓ (tap Profile tab)
Profile Screen
    ↓ (tap "Settings")
Settings Screen
    ↓ (tap "Offline Manager")
Offline Manager Screen
    ↓ (press back)
Settings Screen
    ↓ (press back)
Profile Screen
    ↓ (press back)
Profile Screen (stays at tab root)
```

---

## 🎯 Navigation Rules

### Tab Switching
- **Behavior:** Instant switch, no animation
- **Implementation:** `NoTransitionPage`
- **Current Tab:** Highlighted in primary color
- **Persistence:** Navbar visible on all main screens

### Back Button
- **At Tab Root:** Stays at tab root (or exits app on Android)
- **In Sub-Route:** Navigates to parent route
- **In Nested Route:** Navigates up the hierarchy
- **Never:** Jumps to home unexpectedly ✅

### Deep Linking
- **Supported:** All routes support deep linking
- **Format:** `naijapaper://practice/mock/active/123`
- **Behavior:** Opens specific screen directly

---

## 🏗️ Architecture Benefits

### 1. Persistent Bottom Navigation ✅
- Navbar always visible on main screens
- Smooth tab switching
- Clear visual feedback

### 2. Proper Back Navigation ✅
- Intuitive navigation hierarchy
- No unexpected jumps
- Predictable behavior

### 3. Clean Route Structure ✅
- Nested routes for related screens
- Clear parent-child relationships
- Easy to maintain and extend

### 4. Performance ✅
- No transition animations between tabs
- Efficient route management
- Minimal rebuilds

---

## 📊 Route Statistics

### Total Routes: 42
- **Auth Routes:** 8 (outside shell)
- **Dashboard Routes:** 3 (1 main + 2 sub)
- **Practice Routes:** 10 (1 main + 9 sub)
- **AI Tutor Routes:** 3 (1 main + 2 sub)
- **Community Routes:** 5 (1 main + 4 sub)
- **Profile Routes:** 10 (1 main + 9 sub)
- **Special Routes:** 3 (notifications, parent, admin)

### Navigation Depth
- **Shallowest:** 1 level (tab roots)
- **Deepest:** 3 levels (e.g., /practice/mock/active/:id)
- **Average:** 2 levels

---

## ✅ Implementation Status

- [x] ShellRoute configured
- [x] AppShell wrapper created
- [x] Bottom navigation implemented
- [x] All 42 routes defined
- [x] Nested routes structured
- [x] Back navigation working
- [x] Tab switching functional
- [x] No transition animations
- [x] Current tab highlighting
- [x] Route parameters supported

---

## 🎉 Result

**Navigation is now fully functional with:**
- ✅ Persistent bottom navigation bar
- ✅ Proper back button behavior
- ✅ Clean route hierarchy
- ✅ Smooth tab switching
- ✅ All 42 screens accessible

**Status:** COMPLETE AND WORKING ✅
