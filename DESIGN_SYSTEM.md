# NaijaPaper Design System

## 🎨 Brand Identity

**NaijaPaper** — Nigeria's smartest exam prep app. Green-and-Gold Naija energy. Confident, youthful, rooted in local culture.

### Core Brand Values
- **Confident**: Empowering students to pass their exams
- **Youthful**: Modern, vibrant, and energetic
- **Local**: Rooted in Nigerian culture with Pidgin support
- **Reliable**: Works offline, battery-friendly, data-conscious

---

## 🌈 Color Palette

### Primary Colors

| Color | Hex | Usage |
|-------|-----|-------|
| **Naija Green** | `#1A7A4A` | Main brand, buttons, accents, active states |
| **Gold/Accent** | `#F2C94C` | Badges, premium features, highlights, streaks |
| **Neutral Dark** | `#121212` | Default background (dark mode) |
| **Off-white** | `#F7F9FC` | Light mode background (optional) |

### Semantic Colors

| Color | Hex | Usage |
|-------|-----|-------|
| **Success** | `#38A169` | Correct answers, achievements, positive states |
| **Warning** | `#ED8936` | Needs improvement, caution states |
| **Error** | `#E53E3E` | Wrong answers, errors, danger states |
| **Info** | `#3182CE` | Information, neutral notifications |

### Heatmap Colors

| Color | Hex | Accuracy Range |
|-------|-----|----------------|
| **Red** | `#FC8181` | < 40% (Weak) |
| **Amber** | `#F6AD55` | 40-70% (Improving) |
| **Green** | `#68D391` | > 70% (Strong) |

### Exam Type Colors

| Exam | Hex | Usage |
|------|-----|-------|
| **WAEC** | `#3182CE` | Blue badge |
| **JAMB** | `#805AD5` | Purple badge |
| **NECO** | `#319795` | Teal badge |
| **Post-UTME** | `#DD6B20` | Orange badge |

---

## 📝 Typography

### Font Families
- **Headings**: Inter / Satoshi (Bold, 600-800 weight)
- **Body**: Inter / System Default (Regular, 400-500 weight)
- **Pidgin Highlights**: Bold weight with playful styling

### Type Scale

| Style | Size | Weight | Usage |
|-------|------|--------|-------|
| **Display** | 32-40px | Bold | Hero headlines, major sections |
| **H1** | 28-32px | Bold | Page titles |
| **H2** | 24-28px | SemiBold | Section headers |
| **H3** | 20-24px | SemiBold | Card titles |
| **Body Large** | 16-18px | Regular | Main content |
| **Body** | 14-16px | Regular | Standard text |
| **Caption** | 12-14px | Regular | Metadata, timestamps |
| **Button** | 14-16px | SemiBold | All buttons |

---

## 🎭 Visual Style

### Design Principles
1. **Vibrant & Energetic**: Use bright colors, animations, and illustrations
2. **Nigerian Context**: Incorporate Ankara patterns, local imagery, Lagos vibes
3. **Dark Mode First**: Battery-friendly, high-contrast default theme
4. **Offline-Aware**: Clear indicators for offline/online status
5. **Gamified**: Trophy culture, badges, streaks, leaderboards

### Illustrations
- Nigerian students in school uniforms
- Ankara pattern backgrounds
- Lagos/JAMB exam hall vibes
- Local cultural elements (jollof, naira notes, etc.)

### Animations
- **Lottie**: Streak flames, XP pops, score reveals, trophy celebrations
- **Micro-interactions**: Button presses, card flips, progress bars
- **Transitions**: Smooth page transitions, modal slides

### Empty States
- Playful local memes
- Pidgin text options ("No wahala, start practice now!")
- Encouraging illustrations

---

## 🎯 Component Library

### Buttons

#### Primary Button
- **Background**: Naija Green (`#1A7A4A`)
- **Text**: White
- **Border Radius**: 12px
- **Height**: 48-56px
- **Icon**: HugeIcon (white, 20-24px)
- **States**: Hover (lighter), Pressed (darker), Disabled (grey)

#### Secondary Button
- **Background**: Transparent
- **Border**: 2px solid Naija Green
- **Text**: Naija Green
- **Border Radius**: 12px
- **Height**: 48-56px

#### Gold/Premium Button
- **Background**: Gold (`#F2C94C`)
- **Text**: Dark (`#121212`)
- **Border Radius**: 12px
- **Height**: 48-56px
- **Icon**: HugeIcon (dark, 20-24px)

### Cards

#### Standard Card
- **Background**: White (light) / `#1E1E1E` (dark)
- **Border Radius**: 16px
- **Padding**: 16-20px
- **Shadow**: Subtle elevation
- **Border**: Optional 1px border in dark mode

#### Premium Card
- **Background**: Gold gradient or solid gold with opacity
- **Border**: 2px gold border
- **Icon**: Gold crown/star icon (HugeIcon)

### Icons

**All icons must use HugeIcons package**

#### Icon Sizes
- **Small**: 16px (inline text)
- **Medium**: 20-24px (buttons, list items)
- **Large**: 32-48px (feature cards, empty states)
- **XLarge**: 64px+ (hero sections, celebrations)

#### Icon Colors
- **Primary**: Naija Green
- **Secondary**: Gold
- **On Primary**: White
- **Neutral**: Grey (`#718096`)

### Badges

#### Achievement Badge
- **Shape**: Circle or rounded square
- **Size**: 48-64px
- **Background**: Gold with gradient
- **Icon**: HugeIcon (white)
- **Border**: 2px gold border

#### Exam Type Badge
- **Shape**: Pill (fully rounded)
- **Padding**: 6px 12px
- **Font**: 12px SemiBold
- **Background**: Exam-specific color
- **Text**: White

#### Difficulty Badge
- **Shape**: Pill
- **Colors**: Easy (green), Medium (amber), Hard (red)
- **Size**: Small (compact)

---

## 📱 Screen Patterns

### Navigation

#### Bottom Navigation Bar
- **Height**: 64px
- **Background**: Dark surface (`#1E1E1E`)
- **Active Icon**: Naija Green with label
- **Inactive Icon**: Grey with label
- **Icons**: HugeIcons (24px)
- **Labels**: 12px caption

#### App Bar
- **Height**: 56px
- **Background**: Naija Green (primary) or transparent
- **Title**: White, 20px SemiBold
- **Icons**: HugeIcons (24px, white)
- **Actions**: Max 2-3 icons

### Dashboard Layout

#### Greeting Section
- **Background**: Naija Green gradient
- **Text**: White, large heading
- **Streak Ring**: Animated circular progress (gold)
- **Height**: 200-240px

#### Quick Actions Grid
- **Layout**: 2×2 or 2×3 grid
- **Card Size**: Square or 16:9 ratio
- **Icon**: Large HugeIcon (48px)
- **Background**: Vibrant colors per action type

#### Stats Row
- **Layout**: Horizontal scroll or 3-column grid
- **Icon**: HugeIcon (32px)
- **Value**: Large bold number
- **Label**: Small caption

### Mock Exam Screen

#### Question Display
- **Background**: White card on dark background
- **Question Number**: Top left, bold
- **Timer**: Top right, countdown (red when < 5 min)
- **Question Text**: 18px, readable line height
- **Options**: 4 buttons, full width, 56px height
- **Selected**: Green border, light green background
- **Flagged**: Gold star icon (HugeIcon)

#### Navigation Drawer
- **Grid**: 5×8 or responsive grid
- **Cell Size**: 40px square
- **States**: 
  - Answered: Green background
  - Flagged: Gold border
  - Current: Blue border
  - Unanswered: Grey border

---

## 🎮 Gamification Elements

### Streak Ring
- **Type**: Circular progress indicator
- **Colors**: Gold gradient
- **Animation**: Lottie flame animation
- **Size**: 80-120px
- **Label**: Days count in center

### XP Bar
- **Type**: Linear progress bar
- **Colors**: Green to gold gradient
- **Height**: 8-12px
- **Border Radius**: Full (pill shape)
- **Label**: Current XP / Next level XP

### Leaderboard Podium
- **1st Place**: Gold trophy (HugeIcon), gold background
- **2nd Place**: Silver trophy (HugeIcon), silver background
- **3rd Place**: Bronze trophy (HugeIcon), bronze background
- **Height**: Staggered (1st tallest)

### Badge Showcase
- **Layout**: Grid (3-4 columns)
- **Badge Size**: 64px
- **Locked State**: Greyscale with lock icon (HugeIcon)
- **Unlocked**: Full color with shine animation

---

## 🌍 Localization & Pidgin

### Language Toggle
- **Position**: Settings or inline toggle
- **Options**: English | Pidgin
- **Icon**: HugeIcon language/globe icon
- **Persistence**: Saved to user preferences

### Pidgin Examples
- "Wetin you wan learn today?" (What do you want to learn today?)
- "You don try! Keep am up!" (You've done well! Keep it up!)
- "No wahala, we go help you" (No problem, we'll help you)
- "Your level don high!" (Your level has increased!)

### Pidgin Styling
- **Weight**: Bold or SemiBold
- **Color**: Gold for emphasis
- **Context**: Encouragement, celebrations, empty states

---

## 📦 Component Checklist

### Must Use HugeIcons For:
- ✅ Navigation icons (bottom bar, app bar)
- ✅ Action buttons (share, bookmark, settings)
- ✅ Feature cards (practice, AI tutor, community)
- ✅ Status indicators (correct, wrong, flagged)
- ✅ Empty states (no data, offline)
- ✅ Badges and achievements
- ✅ Exam type icons
- ✅ Subject icons
- ✅ Social actions (like, comment, share)

### Animation Guidelines
- **Duration**: 200-400ms for micro-interactions
- **Easing**: Ease-out for entrances, ease-in for exits
- **Lottie**: Use for celebrations, major state changes
- **Performance**: Optimize for 60fps, battery-friendly

---

## 🎨 Dark Mode (Default)

### Background Hierarchy
1. **App Background**: `#121212`
2. **Surface (Cards)**: `#1E1E1E`
3. **Elevated Surface**: `#2A2A2A`

### Text Colors
- **Primary**: `#FFFFFF` (white)
- **Secondary**: `#B0B0B0` (light grey)
- **Disabled**: `#6B6B6B` (dark grey)

### Borders & Dividers
- **Border**: `#2A2A2A` (subtle)
- **Divider**: `#1E1E1E` (very subtle)

### High Contrast Toggle
- **Purpose**: Accessibility for low vision users
- **Changes**: Increase contrast ratios, bolder borders
- **Icon**: HugeIcon accessibility icon

---

## 📐 Spacing System

| Token | Value | Usage |
|-------|-------|-------|
| `xs` | 4px | Tight spacing, icon padding |
| `sm` | 8px | Small gaps, chip padding |
| `md` | 16px | Standard spacing, card padding |
| `lg` | 24px | Section spacing |
| `xl` | 32px | Major section spacing |
| `2xl` | 48px | Hero section spacing |

---

## 🔧 Implementation Notes

### Flutter Theme Configuration
```dart
ThemeData(
  primaryColor: AppColors.primary,
  colorScheme: ColorScheme.dark(
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    background: AppColors.backgroundDark,
    surface: AppColors.surfaceDark,
  ),
  scaffoldBackgroundColor: AppColors.backgroundDark,
  // ... more theme config
)
```

### HugeIcons Usage
```dart
// Correct usage
HugeIcon(
  icon: HugeIcons.strokeRoundedHome01,
  color: AppColors.primary,
  size: 24,
)

// Wrong - don't use Icon widget with HugeIcons
Icon(HugeIcons.strokeRoundedHome01) // ❌
```

---

## 🚀 Brand Voice

### Tone
- **Confident**: "You fit pass this exam!"
- **Encouraging**: "Small small, you go reach there"
- **Playful**: "E don set! Your streak dey fire 🔥"
- **Respectful**: Balance Pidgin with formal English for serious content

### Messaging Examples
- **Success**: "Correct! You sabi this thing well well!"
- **Error**: "No wahala, try again. You go get am!"
- **Empty State**: "Nothing dey here yet. Make we start?"
- **Offline**: "No data? No problem! We dey offline mode"

---

## 📱 Responsive Design

### Breakpoints
- **Mobile**: < 600px (primary target)
- **Tablet**: 600-900px (landscape support)
- **Desktop**: > 900px (web version future)

### Adaptive Layouts
- **Portrait**: Single column, full-width cards
- **Landscape**: Two-column grid where appropriate
- **Tablet**: Utilize extra space for side panels

---

## ✅ Design Review Checklist

Before shipping any screen:
- [ ] Uses correct brand colors (Naija Green + Gold)
- [ ] All icons are HugeIcons (no Material Icons)
- [ ] Dark mode is default and looks good
- [ ] Animations are smooth (60fps)
- [ ] Offline indicator is visible when offline
- [ ] Text is readable (contrast ratio > 4.5:1)
- [ ] Buttons are large enough (min 48px height)
- [ ] Spacing follows the spacing system
- [ ] Pidgin option is available where appropriate
- [ ] Empty states are playful and encouraging

---

**Last Updated**: May 2026  
**Version**: 2.0  
**Maintained by**: NaijaPaper Design Team
