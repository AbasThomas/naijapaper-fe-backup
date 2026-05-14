# NaijaPaper Lottie Animations

This folder contains Lottie animation files (.json) for the NaijaPaper app.

## Required Animations

### 1. Streak Animations
- **streak_fire.json** - Animated flame for streak ring (gold/orange colors)
- **streak_celebration.json** - Celebration animation when streak milestone reached
- **streak_lost.json** - Sad animation when streak is broken

### 2. Onboarding Animations
- **onboarding_ai_tutor.json** - AI chat bubble with sparkles (green theme)
- **onboarding_offline.json** - Download/offline icon animation (green theme)
- **onboarding_leaderboard.json** - Trophy/podium animation (gold theme)

### 3. Score & Results Animations
- **score_excellent.json** - Celebration for 80%+ scores (gold confetti)
- **score_good.json** - Thumbs up for 60-79% scores (green)
- **score_needs_work.json** - Encouraging animation for <60% (amber)
- **xp_level_up.json** - Level up animation with stars (gold)

### 4. Achievement Animations
- **badge_unlock.json** - Badge unlock with shine effect (gold)
- **trophy_win.json** - Trophy animation for challenges (gold)
- **coin_collect.json** - Coin collection animation (gold)

### 5. Loading & Empty States
- **loading_spinner.json** - Custom loading spinner (green)
- **empty_state_practice.json** - Playful empty state for practice
- **empty_state_bookmarks.json** - Empty bookmarks animation
- **offline_indicator.json** - Offline mode indicator (green)

### 6. AI Tutor Animations
- **ai_thinking.json** - AI processing/thinking animation (green)
- **ai_speaking.json** - AI voice output animation (green)
- **ai_listening.json** - AI listening to voice input (green)

### 7. Community Animations
- **chat_typing.json** - Typing indicator for chat
- **like_animation.json** - Like/upvote animation
- **notification_bell.json** - Notification bell ring

## Where to Get Animations

### Free Sources
1. **LottieFiles** - https://lottiefiles.com/
   - Search for: "fire", "trophy", "celebration", "learning", "offline"
   - Filter by: Free, Green/Gold colors
   
2. **IconScout** - https://iconscout.com/lottie-animations
   - Free tier available
   
3. **Lordicon** - https://lordicon.com/
   - Animated icons with Lottie export

### Custom Animations
For brand-specific animations, consider:
- **Fiverr** - Hire Lottie animators
- **Upwork** - Professional animation designers
- **After Effects** - Create custom animations with Bodymovin plugin

## Color Customization

All animations should use NaijaPaper brand colors:
- **Primary Green**: #1A7A4A
- **Gold**: #F2C94C
- **White**: #FFFFFF (for dark mode)

Most Lottie files can be edited in:
- LottieFiles Editor (online)
- After Effects (with Bodymovin)
- Code (JSON editing for simple color changes)

## File Naming Convention

- Use lowercase with underscores
- Be descriptive: `streak_fire.json` not `fire.json`
- Group by feature: `onboarding_*.json`, `score_*.json`

## Performance Tips

- Keep file size under 100KB per animation
- Optimize with LottieFiles optimizer
- Use simple shapes and fewer layers
- Avoid complex gradients and effects
- Test on low-end devices

## Implementation Example

```dart
import 'package:lottie/lottie.dart';

// Basic usage
Lottie.asset(
  'assets/animations/streak_fire.json',
  width: 120,
  height: 120,
  fit: BoxFit.contain,
)

// With controller for play/pause
AnimationController controller;
Lottie.asset(
  'assets/animations/badge_unlock.json',
  controller: controller,
  onLoaded: (composition) {
    controller.duration = composition.duration;
    controller.forward();
  },
)

// Repeat animation
Lottie.asset(
  'assets/animations/ai_thinking.json',
  repeat: true,
)
```

## Current Status

| Animation | Status | Priority | Notes |
|-----------|--------|----------|-------|
| streak_fire.json | ⏳ Needed | High | Core feature |
| onboarding_ai_tutor.json | ⏳ Needed | High | First impression |
| onboarding_offline.json | ⏳ Needed | High | First impression |
| onboarding_leaderboard.json | ⏳ Needed | High | First impression |
| score_excellent.json | ⏳ Needed | Medium | User engagement |
| badge_unlock.json | ⏳ Needed | Medium | Gamification |
| loading_spinner.json | ⏳ Needed | Low | Nice to have |

## Temporary Placeholders

Until Lottie files are added, the app uses:
- HugeIcons as static icons
- Flutter's built-in animations
- Placeholder images

---

**Last Updated**: May 2026  
**Maintained by**: NaijaPaper Design Team
