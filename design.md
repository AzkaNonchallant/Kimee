# LIFETRACK — Design System & UI Guidelines

**Product:** LIFETRACK  
**Version:** 1.0  
**Design System:** Arctic Blue  
**Visual Direction:** Premium Soft Glassmorphism  
**Platform:** Flutter / iOS-first

---

# 1. Design Philosophy

## 1.1 Visual Identity

LIFETRACK uses a premium minimalist interface inspired by modern iOS applications.

The interface combines:

- Soft glassmorphism.
- Frosted glass surfaces.
- Light gradient backgrounds.
- Rounded cards.
- Minimal data visualization.
- Subtle shadows.
- Clean typography.
- Floating navigation.

The design should feel calm, sophisticated, and highly readable.

## 1.2 Design Principles

### Clarity First

Visual effects must never compromise readability.

### Consistency

All modules must share the same design language.

### Soft Depth

Use transparency, blur, subtle borders, and shadows to establish hierarchy.

### Minimal Interaction

Reduce unnecessary controls and prioritize frequently used actions.

### Data Visualization

Present complex personal data through understandable cards, charts, and summaries.

---

# 2. Color System

## 2.1 Primary Palette — Arctic Blue

| Token | HEX | Usage |
|---|---|---|
| primaryNavy | #172B45 | Main primary color |
| primarySteel | #56748F | Secondary primary |
| primaryIce | #B8D4E8 | Soft accent |
| primaryMist | #DCE8F0 | Light accent |
| background | #F4F7FA | Main background |
| surface | #FFFFFF | Cards |
| secondaryText | #8291A2 | Supporting text |
| border | #E5EBF0 | Dividers and borders |

## 2.2 Semantic Colors

| Token | HEX | Usage |
|---|---|---|
| success | #4FAE91 | Completed and successful |
| warning | #E9B86B | Warning states |
| danger | #D97878 | Errors and overdue |
| info | #6D9DC0 | Informational states |

## 2.3 Module Accent Colors

| Module | Color | HEX |
|---|---|---|
| Tasks | Steel Blue | #56748F |
| Calendar | Ice Blue | #8CAFC9 |
| Workout | Soft Teal | #77AFC3 |
| Finance | Sage Green | #75A995 |
| Analytics | Deep Navy | #294661 |
| Notifications | Soft Coral | #D97878 |

Module colors should be accents, not independent primary palettes.

## 2.4 Color Usage Rules

- Use Navy for primary actions.
- Use White for primary card surfaces.
- Use Cloud background for application surfaces.
- Use Steel Blue for secondary controls.
- Use semantic colors only when their meaning is clear.
- Avoid excessive saturated gradients.
- Never rely on color alone to communicate status.

---

# 3. Typography

## 3.1 Font Family

Primary:
- SF Pro Display
- SF Pro Text

Cross-platform fallback:
- Inter
- Manrope

## 3.2 Type Scale

| Style | Size | Weight |
|---|---:|---|
| Display Large | 46 | Light |
| Display Medium | 38 | Regular |
| H1 | 30 | Semibold |
| H2 | 24 | Semibold |
| H3 | 20 | Semibold |
| H4 | 17 | Medium |
| Body Large | 16 | Regular |
| Body | 14 | Regular |
| Label | 12 | Medium |
| Caption | 11 | Regular |

All sizes are in logical pixels.

## 3.3 Typography Rules

- Use large typography for key metrics.
- Avoid all-caps headings except short metadata labels.
- Use medium or semibold weights for section titles.
- Use secondary text colors for supporting information.
- Maintain sufficient contrast.

---

# 4. Spacing System

Use a 4-point spacing scale.

| Token | Value |
|---|---:|
| spacingXS | 4 |
| spacingSM | 8 |
| spacingMD | 12 |
| spacingLG | 16 |
| spacingXL | 24 |
| spacing2XL | 32 |
| spacing3XL | 40 |
| spacing4XL | 48 |

Recommended page padding:

```text
Horizontal: 20px
Vertical: 20px
Section gap: 24px
Card gap: 12–16px
```

---

# 5. Radius System

| Token | Value | Usage |
|---|---:|---|
| radiusSM | 12 | Small controls |
| radiusMD | 18 | Standard cards |
| radiusLG | 24 | Main cards |
| radiusXL | 30 | Hero containers |
| radiusPill | 100 | Pills and buttons |

Avoid mixing too many radius values within one screen.

---

# 6. Elevation & Effects

## 6.1 Shadow

Standard card:

```text
Color: Navy at 5% opacity
Blur: 20px
Offset: 0px, 6px
Spread: 0px
```

Floating navigation:

```text
Color: Navy at 8% opacity
Blur: 28px
Offset: 0px, 8px
```

## 6.2 Glassmorphism

Glass surfaces should use:

- White translucent background.
- Background blur.
- Thin white or neutral border.
- Soft shadow.
- Rounded corners.

Recommended visual treatment:

```text
Background: White 65–80%
Blur sigma: 12–20
Border: White 45–70%
Radius: 24px
```

These are starting values, not mandatory settings for every component.

## 6.3 Glass Usage Rules

Use glass effects for:

- Floating navigation.
- Floating action surfaces.
- Overlay panels.
- Hero secondary elements.
- Bottom sheets.

Avoid using strong blur for:

- Long text.
- Dense tables.
- Financial transaction lists.
- Complex forms.

Main content cards should prioritize solid or near-solid backgrounds.

---

# 7. Component Library

All reusable components must be implemented in the shared design system.

## 7.1 GlassContainer

Purpose: Reusable frosted-glass surface.

Properties:

```dart
class GlassContainer {
  final Widget child;
  final double radius;
  final double blur;
  final Color backgroundColor;
  final EdgeInsetsGeometry padding;
  final Border? border;
}
```

Behavior:
- Supports optional blur.
- Supports configurable transparency.
- Supports custom radius.
- Must remain readable on different backgrounds.

## 7.2 GlassCard

Purpose: Main reusable card component.

Variants:
- Default
- Elevated
- Transparent
- Highlighted

Properties:
- Child.
- Padding.
- Radius.
- Background.
- Shadow.
- Optional border.

## 7.3 GradientHeader

Purpose: Main page header.

Features:
- Personalized greeting.
- Current date.
- Optional contextual subtitle.
- Optional profile action.
- Optional notification action.

Background:
- Deep Navy to Steel Blue gradient.

## 7.4 StatCard

Purpose: Display numerical summaries.

Required elements:
- Label.
- Value.
- Icon.
- Optional trend.
- Optional description.

Variants:
- Compact
- Standard
- Featured

## 7.5 ProgressIndicator

Purpose: Show progress toward a goal.

Variants:
- Linear
- Circular
- Mini progress

Rules:
- Progress values must come from actual data.
- Empty states must be supported.
- Use accessible labels.

## 7.6 QuickActionButton

Purpose: Provide quick access to common actions.

Examples:
- Add Task.
- Add Expense.
- Start Workout.
- Add Event.

Variants:
- Primary
- Secondary
- Icon Only
- Glass

## 7.7 SectionHeader

Purpose: Standardize section titles.

Elements:
- Title.
- Optional subtitle.
- Optional View All action.

## 7.8 FloatingNavBar

Purpose: Main navigation.

Destinations:

1. Home
2. Calendar
3. Workout
4. Finance
5. Profile

Design:
- Floating surface.
- White translucent background.
- Soft shadow.
- Rounded pill or rounded container.
- Active icon highlighted in Navy.
- Inactive icons in Slate.

The navigation must account for device safe areas.

## 7.9 BottomSheetContainer

Purpose: Standardized modal and quick-action surface.

Use cases:
- Quick task.
- Quick expense.
- Event details.
- Filter selection.
- Transaction details.

Features:
- Rounded upper corners.
- Drag handle.
- Safe-area handling.
- Scrollable content.
- Keyboard-aware layout.

---

# 8. Screen Specifications

## 8.1 Home Dashboard

### Layout

```text
Home
│
├── Status Bar
│
├── Header
│   ├── Date
│   ├── Greeting
│   ├── Search
│   └── Notifications
│
├── Daily Progress Hero
│   ├── Completion Percentage
│   ├── Progress Indicator
│   └── Summary
│
├── Overview
│   ├── Task Statistics
│   ├── Workout Statistics
│   ├── Finance Statistics
│   └── Schedule Statistics
│
├── Quick Actions
│   ├── Add Task
│   ├── Add Expense
│   └── Start Workout
│
├── Today's Schedule
│
├── Recent Activity
│
└── Floating Navigation
```

### Design Rules

- The greeting should be visually prominent.
- Daily progress is the primary hero element.
- Overview cards should use a two-column grid where screen width permits.
- Upcoming activities should use a vertical timeline.
- Avoid overcrowding the initial viewport.

## 8.2 Calendar Screen

### Layout

```text
Calendar
│
├── Header
│   ├── Month / Date
│   └── Add Event
│
├── View Selector
│   ├── Month
│   ├── Week
│   └── Agenda
│
├── Date Navigation
│
├── Event Filters
│
├── Calendar Visualization
│
├── Selected Date Events
│
└── Floating Navigation
```

### Design Rules

- Use small event indicators for month view.
- Use readable time labels in week view.
- Use timeline cards in agenda view.
- Distinguish event types through subtle accents.
- Keep event colors consistent with module accents.

## 8.3 Workout Screen

### Layout

```text
Workout
│
├── Header
│
├── Weekly Activity Summary
│
├── Active Workout Plan
│
├── Today's Workout
│
├── Exercise Library
│
├── Recent Sessions
│
└── Floating Navigation
```

### Design Rules

- Show workout duration and completion status.
- Display exercises as compact cards.
- Use visual hierarchy for sets, reps, and weights.
- Make Start Workout a prominent action.
- Maintain historical session information.

## 8.4 Finance Screen

### Layout

```text
Finance
│
├── Header
│
├── Total Balance
│
├── Wallet Selector
│
├── Income / Expense Summary
│
├── Expense Analytics
│
├── Recent Transactions
│
├── Quick Finance Action
│
└── Floating Navigation
```

### Design Rules

- Financial amounts must be highly readable.
- Use consistent currency formatting.
- Distinguish income and expenses.
- Avoid overly decorative chart designs.
- Never calculate authoritative balances independently from backend data.
- Provide clear transaction status.

## 8.5 Profile and Settings

### Layout

```text
Profile
│
├── User Information
├── Preferences
├── Notification Settings
├── Daily Summary Settings
├── Appearance
├── Account Settings
└── About LIFETRACK
```

---

# 9. Interaction & Animation

## 9.1 Animation Durations

| Interaction | Duration |
|---|---:|
| Button press | 120ms |
| Card transition | 200ms |
| Page transition | 250ms |
| Bottom sheet | 300ms |
| Progress animation | 500ms |

## 9.2 Motion Guidelines

- Use ease-out for entering elements.
- Use ease-in-out for state transitions.
- Avoid excessive bouncing.
- Avoid continuous decorative animation.
- Respect reduced-motion preferences.

## 9.3 Micro-interactions

Recommended:
- Button scale feedback.
- Smooth card transitions.
- Animated progress updates.
- Subtle icon state changes.
- Haptic feedback for important actions where appropriate.

---

# 10. Iconography

Preferred icon library:
- Lucide Icons.
- Cupertino Icons for native iOS-specific interactions.

Rules:
- Use consistent stroke weights.
- Avoid mixing filled and outlined styles without purpose.
- Use semantic icons.
- Use a consistent icon size scale.

Recommended sizes:

```text
Small: 16px
Default: 20px
Large: 24px
Featured: 28px
```

---

# 11. Responsive Layout

## Mobile

Primary design target.

- Single-column layout.
- Two-column stat cards where appropriate.
- Floating navigation.
- Scrollable content.

## Tablet

- Wider content margins.
- Two-column dashboard sections.
- Optional navigation rail.
- Better use of horizontal space.

## Safe Areas

All screens must account for:
- Status bar.
- Dynamic Island.
- Home indicator.
- Keyboard.
- Device-specific screen insets.

Do not hardcode device dimensions.

---

# 12. Flutter Implementation Guidelines

## 12.1 Architecture

Use feature-first architecture with Riverpod.

```text
lib/
├── app/
│   ├── app.dart
│   ├── router.dart
│   └── theme/
│
├── core/
│   ├── constants/
│   ├── theme/
│   ├── network/
│   ├── errors/
│   └── widgets/
│
├── shared/
│   ├── components/
│   ├── models/
│   └── providers/
│
└── features/
    ├── home/
    ├── tasks/
    ├── calendar/
    ├── workout/
    ├── finance/
    ├── notifications/
    ├── analytics/
    └── settings/
```

Each feature should contain:

```text
feature/
├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
│
├── domain/
│   ├── entities/
│   └── repositories/
│
└── presentation/
    ├── providers/
    ├── screens/
    └── widgets/
```

## 12.2 Theme Management

Centralize:
- Color scheme.
- Typography.
- Radius.
- Spacing.
- Shadows.
- Component themes.

Do not define colors or spacing independently in individual screens.

## 12.3 State Management

Use Riverpod for:
- API state.
- Screen state.
- Filters.
- Form state.
- Authentication state.
- Dashboard aggregation state.

Use appropriate loading, error, data, and empty states.

## 12.4 API Integration

- Keep API calls inside repositories or data sources.
- Do not call HTTP clients directly from widgets.
- Use typed models.
- Handle pagination.
- Handle API validation errors.
- Handle authentication expiration.
- Preserve backend as the authoritative source.

---

# 13. Accessibility

- Maintain readable contrast.
- Support dynamic text scaling where practical.
- Provide semantic labels.
- Use touch targets of approximately 44–48 logical pixels.
- Do not rely solely on color for status.
- Support screen readers.
- Respect system accessibility settings.

---

# 14. Design Quality Checklist

Before considering a screen complete:

- [ ] Uses Arctic Blue tokens.
- [ ] Uses consistent typography.
- [ ] Uses shared spacing.
- [ ] Uses approved radius values.
- [ ] Uses consistent card styles.
- [ ] Glass effects remain readable.
- [ ] Supports loading state.
- [ ] Supports empty state.
- [ ] Supports error state.
- [ ] Supports keyboard and safe areas.
- [ ] Supports different screen sizes.
- [ ] Interactions have appropriate feedback.
- [ ] No overflow or clipped text.
- [ ] Accessibility has been considered.

---

# 15. Final Design Direction

LIFETRACK must maintain a premium, calm, and cohesive visual identity.

The interface should communicate that every module is part of the same personal ecosystem.

**Primary visual identity:**

- Arctic Blue.
- Soft Glassmorphism.
- Premium Minimalism.
- Modern iOS-inspired layout.
- Data-driven dashboard.
- Subtle interaction.

**Design principle:**

"Make complex personal life management feel simple."

LIFETRACK — Life, in Balance.