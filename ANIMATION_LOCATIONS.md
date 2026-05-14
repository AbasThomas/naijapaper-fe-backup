# 🎬 Animation Locations in NaijaPaper

## Visual Guide to Where Animations Appear

---

## 1. 🎓 Onboarding/Welcome Screen

**Route**: `/welcome` (First time users)  
**File**: `lib/features/auth/presentation/welcome_screen.dart`

```
┌─────────────────────────────────┐
│          [Skip Button]          │
│                                 │
│                                 │
│      ┌─────────────────┐       │
│      │                 │       │
│      │   🤖 AI TUTOR   │       │  ← Lottie Animation
│      │   ANIMATION     │       │    (ai_tutor.json)
│      │                 │       │
│      └─────────────────┘       │
│                                 │
│   AI Tutor in Your Language    │
│                                 │
│  Get explanations in English   │
│  or Pidgin. Your AI study      │
│  coach understands you.        │
│                                 │
│         ● ○ ○                  │  ← Page indicators
│                                 │
│    [Get Started Button]        │
│                                 │
│  I already have an account     │
└─────────────────────────────────┘

Page 1 of 3: AI Tutor (Green theme)
```

```
┌─────────────────────────────────┐
│          [Skip Button]          │
│                                 │
│                                 │
│      ┌─────────────────┐       │
│      │                 │       │
│      │  📥 OFFLINE     │       │  ← Lottie Animation
│      │   ANIMATION     │       │    (offline.json)
│      │                 │       │
│      └─────────────────┘       │
│                                 │
│     Works Without Data         │
│                                 │
│  Download subjects and         │
│  practice offline. No data,    │
│  no problem.                   │
│                                 │
│         ○ ● ○                  │  ← Page indicators
│                                 │
│    [Get Started Button]        │
│                                 │
│  I already have an account     │
└─────────────────────────────────┘

Page 2 of 3: Offline Mode (Green theme)
```

```
┌─────────────────────────────────┐
│          [Skip Button]          │
│                                 │
│                                 │
│      ┌─────────────────┐       │
│      │                 │       │
│      │  🏆 TROPHY      │       │  ← Lottie Animation
│      │   ANIMATION     │       │    (leaderboard.json)
│      │                 │       │
│      └─────────────────┘       │
│                                 │
│    Beat the Leaderboard        │
│                                 │
│  Compete with students         │
│  nationwide. Earn XP, badges,  │
│  and bragging rights.          │
│                                 │
│         ○ ○ ●                  │  ← Page indicators
│                                 │
│    [Get Started Button]        │
│                                 │
│  I already have an account     │
└─────────────────────────────────┘

Page 3 of 3: Leaderboard (Gold theme)
```

---

## 2. 🔥 Dashboard Streak Ring

**Route**: `/dashboard` (Home screen)  
**File**: `lib/features/dashboard/dashboard_screen.dart`  
**Widget**: `lib/shared/widgets/streak_ring.dart`

```
┌─────────────────────────────────┐
│  NaijaPaper          🔔 ⚙️      │
│                                 │
│  ┌───────────────────────────┐ │
│  │  Good Morning, Tunde! 👋  │ │
│  │                           │ │
│  │       ┌─────────┐         │ │
│  │      ╱           ╲        │ │
│  │     │   ┌─────┐   │       │ │
│  │     │   │ 🔥  │   │       │ │  ← Lottie Animation
│  │     │   │ 7   │   │       │ │    (streak.json)
│  │     │   └─────┘   │       │ │    Inside progress ring
│  │      ╲           ╱        │ │
│  │       └─────────┘         │ │
│  │                           │ │
│  │   7-day streak! 🎉        │ │
│  └───────────────────────────┘ │
│                                 │
│  ┌─────────┐  ┌─────────┐     │
│  │ Daily   │  │ Mock    │     │
│  │ Drill   │  │ Exam    │     │
│  └─────────┘  └─────────┘     │
│                                 │
│  📊 Your Progress              │
│  ┌───────────────────────────┐ │
│  │ [Heatmap preview]         │ │
│  └───────────────────────────┘ │
└─────────────────────────────────┘

Dashboard Home Screen
```

### Streak Ring Details

```
     Outer Ring (Progress)
    ╱                     ╲
   │   ┌───────────────┐   │
   │   │               │   │
   │   │   🔥 FLAME    │   │  ← Animated Lottie
   │   │   ANIMATION   │   │     (loops continuously)
   │   │               │   │
   │   │      7        │   │  ← Streak count
   │   │               │   │
   │   └───────────────┘   │
    ╲                     ╱
     Gold gradient ring

Size: 140px on dashboard
Animation: 70px (50% of ring size)
Colors: Gold (#F2C94C) → Green (#25A863)
```

---

## 3. 💔 Streak Lost Animation (Future)

**File**: `assets/animations/fire_disappear_streak_lost.json`  
**Status**: Ready but not yet implemented

**Suggested Usage**: Show in a modal or notification when user's streak breaks

```
┌─────────────────────────────────┐
│                                 │
│      ┌─────────────────┐       │
│      │                 │       │
│      │  🔥 → 💨        │       │  ← Lottie Animation
│      │  DISAPPEARING   │       │    (fire_disappear_streak_lost.json)
│      │  FLAME          │       │    Plays once
│      │                 │       │
│      └─────────────────┘       │
│                                 │
│    Streak Lost! 😢             │
│                                 │
│  Your 7-day streak ended.      │
│  No wahala! Start again today. │
│                                 │
│    [Start New Streak]          │
│                                 │
└─────────────────────────────────┘

Modal/Dialog (Future Implementation)
```

---

## 🎨 Animation Characteristics

### Onboarding Animations
- **Size**: 280px height
- **Behavior**: Loop continuously
- **Theme**: 
  - Pages 1-2: Green (#1A7A4A)
  - Page 3: Gold (#F2C94C)
- **Fallback**: Gradient circle with icon

### Streak Animation
- **Size**: 50% of ring size (70px on dashboard)
- **Behavior**: Loop continuously
- **Theme**: Gold (#F2C94C)
- **Fallback**: Gradient circle with fire icon
- **Context**: Inside circular progress ring

### Streak Lost Animation
- **Size**: Flexible (suggested 200px)
- **Behavior**: Play once (no loop)
- **Theme**: Gold fading to grey
- **Fallback**: Static icon
- **Context**: Modal or notification

---

## 📱 Screen Flow with Animations

```
App Launch
    ↓
┌─────────────────┐
│  Splash Screen  │
│  (Logo + Name)  │
└─────────────────┘
    ↓
┌─────────────────┐
│  Welcome Screen │  ← 🎬 Onboarding Animations
│  (3 pages)      │     (ai_tutor, offline, leaderboard)
└─────────────────┘
    ↓
┌─────────────────┐
│  Sign Up        │
└─────────────────┘
    ↓
┌─────────────────┐
│  Profile Setup  │
└─────────────────┘
    ↓
┌─────────────────┐
│  Dashboard      │  ← 🔥 Streak Animation
│  (Home)         │     (streak.json in ring)
└─────────────────┘
```

---

## 🎯 Animation Triggers

### Onboarding
- **Trigger**: User opens app for first time
- **Duration**: User-controlled (swipe through pages)
- **Frequency**: Once per install (unless onboarding reset)

### Streak Ring
- **Trigger**: Dashboard loads
- **Duration**: Continuous (while on dashboard)
- **Frequency**: Every time dashboard is viewed

### Streak Lost (Future)
- **Trigger**: User's streak breaks (missed a day)
- **Duration**: 2-3 seconds (one-time play)
- **Frequency**: Only when streak is lost

---

## 🔧 Technical Implementation

### File Paths
```
assets/
└── animations/
    ├── ai_tutor.json           ← Onboarding page 1
    ├── offline.json            ← Onboarding page 2
    ├── leaderboard.json        ← Onboarding page 3
    ├── streak.json             ← Active streak display
    └── fire_disappear_streak_lost.json  ← Streak lost (future)
```

### Widget Hierarchy

#### Onboarding
```
WelcomeScreen
└── PageView
    └── _buildPage()
        └── Lottie.asset()  ← Animation here
```

#### Streak Ring
```
DashboardScreen
└── StreakRing
    └── Stack
        ├── CustomPaint (ring)
        └── Lottie.asset()  ← Animation here
```

---

## 📊 Animation Performance

### File Sizes
- `ai_tutor.json`: ~50KB
- `offline.json`: ~45KB
- `leaderboard.json`: ~55KB
- `streak.json`: ~40KB
- `fire_disappear_streak_lost.json`: ~60KB

**Total**: ~250KB (acceptable for mobile)

### Performance Targets
- **Frame Rate**: 60fps
- **Load Time**: < 100ms
- **Memory**: < 10MB per animation
- **Battery Impact**: Minimal (optimized loops)

---

## ✅ Verification Checklist

### Visual Testing
- [ ] Onboarding page 1 animation plays smoothly
- [ ] Onboarding page 2 animation plays smoothly
- [ ] Onboarding page 3 animation plays smoothly
- [ ] Streak ring animation plays on dashboard
- [ ] All animations loop correctly
- [ ] Fallback UI displays if animation fails

### Interaction Testing
- [ ] Swipe between onboarding pages works
- [ ] Animations don't block user interaction
- [ ] Skip button works during animations
- [ ] Dashboard loads with streak animation

### Performance Testing
- [ ] No frame drops during animations
- [ ] Smooth transitions between screens
- [ ] Low memory usage
- [ ] Battery drain is acceptable

---

**Last Updated**: May 2026  
**Status**: ✅ Implemented and Ready for Testing
