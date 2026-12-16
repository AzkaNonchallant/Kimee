# LIFETRACK — Product Requirements Document

**Product:** LIFETRACK  
**Tagline:** Life, in Balance.  
**Document:** Product Requirements Document  
**Version:** 1.0  
**Status:** Backend Phase 2–6 Complete  
**Platform:** iOS-first, cross-platform capable  
**Frontend:** Flutter  
**State Management:** Riverpod  
**Backend:** Laravel REST API  
**Database:** MariaDB  
**Design Direction:** Arctic Blue — Premium Soft Glassmorphism

---

# 1. Product Overview

## 1.1 Vision

LIFETRACK is an integrated personal life management application designed to help users organize, monitor, and improve different aspects of their daily lives in one unified ecosystem.

The application combines:

- Task Management
- Unified Calendar
- Workout Management
- Personal Finance
- Quick Capture
- Notifications
- Personal Analytics

Rather than requiring users to switch between multiple productivity applications, LIFETRACK provides a centralized environment to manage everyday activities.

## 1.2 Product Philosophy

LIFETRACK follows three fundamental principles:

1. **Unified:** All personal activities are connected through one ecosystem.
2. **Simple:** Complex information should be presented through an intuitive interface.
3. **Insightful:** Raw activity data should become useful information for personal decision-making.

## 1.3 Product Goals

- Centralize personal productivity and lifestyle management.
- Make daily planning easier through a unified calendar.
- Help users maintain consistent workout routines.
- Provide accurate personal financial tracking.
- Reduce friction when recording tasks and transactions.
- Provide meaningful analytics about personal activities.
- Deliver a premium and consistent mobile experience.

## 1.4 Non-Goals

The initial product is not intended to become:

- A banking or payment processing application.
- A social fitness platform.
- A medical diagnosis or healthcare application.
- A full accounting or enterprise ERP system.
- A collaborative project management platform.

---

# 2. Target Users

## 2.1 Primary Persona

**The Personal Productivity User**

People who want to manage their daily schedules, personal finances, fitness routines, and responsibilities in one application.

Characteristics:

- Uses a smartphone as their primary productivity device.
- Has multiple daily responsibilities.
- Wants visibility into personal progress.
- Needs an easy way to record financial transactions.
- Wants a consistent workout schedule.

## 2.2 User Problems

| Problem | LIFETRACK Solution |
|---|---|
| Tasks and schedules are separated | Unified Calendar |
| Workout routines are difficult to track | Workout Management |
| Expenses are easily forgotten | Quick Finance Capture |
| Financial records are fragmented | Wallet and Ledger |
| Progress is difficult to measure | Personal Analytics |
| Too many applications are required | Unified Dashboard |

---

# 3. Product Architecture

## 3.1 Main Modules

The application consists of seven primary modules.

| Module | Responsibility |
|---|---|
| Home | Personal overview and daily progress |
| Tasks | Todo and task management |
| Calendar | Unified event management |
| Workout | Exercise, plans, and sessions |
| Finance | Wallets and transactions |
| Notifications | Personal activity notifications |
| Analytics | Cross-module insights |
| Settings | User preferences |

## 3.2 Navigation Structure

Bottom navigation:

1. Home
2. Calendar
3. Workout
4. Finance
5. Profile

Tasks, notifications, quick capture, and analytics are accessible through the Home dashboard and contextual navigation.

## 3.3 High-Level Architecture

```text
LIFETRACK
│
├── Flutter Application
│   ├── Presentation Layer
│   ├── Riverpod State Management
│   ├── Domain Layer
│   ├── Data Layer
│   └── API Client
│
├── Laravel REST API
│   ├── Authentication
│   ├── Task Module
│   ├── Calendar Module
│   ├── Workout Module
│   ├── Finance Module
│   ├── Quick Capture Module
│   ├── Notification Module
│   └── Analytics Module
│
└── MariaDB
    ├── User Data
    ├── Task Data
    ├── Calendar Data
    ├── Workout Data
    ├── Financial Data
    └── Notification Data
```

---

# 4. Functional Requirements

## 4.1 Home Dashboard

**Objective:** Provide an overview of the user's daily activities.

### Features

- Personalized greeting.
- Current date.
- Daily progress percentage.
- Task completion summary.
- Workout summary.
- Financial overview.
- Upcoming events.
- Recent transactions.
- Notification indicator.
- Quick capture actions.

### Daily Progress

The dashboard should aggregate relevant daily activities.

The progress calculation must use a clearly defined set of eligible activities and must not count the same activity multiple times.

The application should display:

- Completed activities.
- Total eligible activities.
- Completion percentage.

Example:

```text
Daily Progress
78.5%

8 of 10 activities completed
```

### Acceptance Criteria

- Dashboard data reflects current user data.
- Users can navigate from summary cards to the corresponding module.
- Empty states are displayed when no data exists.
- Loading and error states are supported.
- Dashboard values must not be fabricated when source data is unavailable.

---

## 4.2 Task Management

**Objective:** Manage personal responsibilities and tasks.

### Features

- Create tasks.
- Edit tasks.
- Delete tasks.
- Mark tasks as completed.
- Set due dates.
- Set priorities.
- Set reminders.
- Support recurring tasks.
- View task status.

### Task States

- Pending
- In Progress
- Completed
- Cancelled

### Requirements

- Tasks must belong to their respective users.
- Recurring tasks must be calculated for each applicable date.
- Task changes must be reflected in the unified calendar.
- Completed tasks must remain available for historical records.

---

## 4.3 Unified Calendar

**Objective:** Display all relevant activities in one calendar.

### Supported Views

- Month
- Week
- Agenda

### Event Sources

Calendar events are normalized from four existing source tables.

The frontend must consume the normalized calendar response rather than independently combining database sources.

### Features

- Display tasks.
- Display workout sessions.
- Display financial-related scheduled events where supported by the source data.
- Display other supported event sources.
- Filter events by type.
- Display event counts per date.
- Navigate between dates.
- Open event details.

### API

```http
GET /calendar/events
GET /calendar/summary
```

Query parameters:

```text
view=month|week|agenda
types[]=task
types[]=workout
```

### Acceptance Criteria

- Month, week, and agenda views display the same underlying events.
- Recurring tasks appear on every applicable date.
- Filters update the displayed events.
- Event counts correspond to the underlying event data.
- Date and timezone handling remain consistent.

---

## 4.4 Workout Management

**Objective:** Help users create, schedule, and track workout routines.

### Exercise Library

- Browse global exercises.
- Create custom exercises.
- View exercise details.
- Activate and deactivate exercises.
- Distinguish global and user-owned exercises.

### Workout Plans

- Create workout plans.
- Assign workout days.
- Add exercises to each day.
- Set exercise ordering.
- Configure planned sets and repetitions.
- Manage plan activation.

### Workout Sessions

- Start a session from a workout plan.
- Create a custom session.
- Record sets.
- Record repetitions.
- Record weight.
- Complete or skip a session.
- View session history.

### Data Integrity

- Session names and exercise names must use historical snapshots.
- Completed sessions must not be silently deleted.
- Used programs and exercises must be deactivated rather than destructively removed when historical integrity requires them.

### API Resources

```http
/exercises
/workout-plans
/workout-sessions
```

---

## 4.5 Personal Finance

**Objective:** Provide reliable personal financial tracking.

### Features

- Multiple wallets.
- Wallet balance overview.
- Income transactions.
- Expense transactions.
- Transaction history.
- Transaction categories.
- Wallet mutations.
- Balance reconciliation.
- Financial analytics.

### Financial Integrity

LedgerService is the single mutation pathway for wallet balances.

All balance-changing operations must:

- Use decimal-safe arithmetic.
- Maintain transaction consistency.
- Preserve mutation history.
- Prevent duplicate operations.
- Support reconciliation.

### API

```http
GET /wallets
GET /wallets/{id}/mutations
GET /wallets/{id}/reconcile
```

### Reconciliation

The application must display:

- Opening balance.
- Total mutations.
- Expected balance.
- Stored balance.
- Difference.
- Match status.

The frontend must not independently modify or calculate the authoritative wallet balance.

---

## 4.6 Quick Capture

**Objective:** Reduce the time needed to record everyday activities.

### Quick Todo

```http
POST /quick/todo
```

Users can quickly create tasks without opening the full task form.

### Quick Finance

```http
POST /quick/finance
```

Users can quickly record financial transactions.

### Requirements

- Automatically select the wallet when exactly one active wallet is available.
- Require wallet selection when multiple wallets exist.
- Prevent duplicate submissions using idempotency.
- Display confirmation after successful submission.
- Handle network failures without creating duplicate records.

---

## 4.7 Transaction Import

**Objective:** Allow users to review imported transactions before recording them.

### Workflow

```text
Import
  ↓
Pending
  ↓
Edit Transaction
  ↓
Confirm or Reject
  ↓
Confirmed Transaction
  ↓
Ledger Mutation
```

### Requirements

- Imported records must initially remain pending.
- Users can edit pending records.
- Users can confirm or reject imports.
- Confirmation creates a transaction and mutation atomically.
- Wallet currency must match transaction currency.
- Confirmed imports cannot be edited or deleted.
- Idempotency must be enforced per user.

### API

```http
/transaction-imports
```

---

## 4.8 Notifications

**Objective:** Keep users informed about relevant activities.

### Features

- Generate notifications from existing sources.
- Deduplicate notifications.
- Unread count.
- Mark as read.
- Mark all as read.
- Delete notifications.
- Configure notification preferences.
- Daily summary.

### Requirements

- Notification preferences must be respected.
- Daily summaries must follow the user's local configured time.
- Repeated generation must not create duplicate notifications.

---

## 4.9 Settings

**Objective:** Provide centralized user preferences.

### Features

- Personal preferences.
- Notification preferences.
- Daily summary time.
- Timezone-related settings.
- Display preferences.

### API

```http
GET /settings
PATCH /settings
```

The frontend must support default settings when a user has not customized their preferences.

---

## 4.10 Analytics

**Objective:** Transform personal activity data into useful insights.

### Analytics Categories

**Productivity**
- Task completion ratio.
- Completed tasks.
- Pending tasks.
- Activity trends.

**Workout**
- Workout frequency.
- Total training volume.
- Session completion.
- Exercise history.

**Finance**
- Total income.
- Total expenses.
- Expense by category.
- Wallet summaries.
- Financial trends.

### Requirements

- Aggregations must use authoritative source tables.
- Workout volume must preserve decimal precision.
- Financial calculations must remain consistent with ledger data.
- Date range filters must be supported.
- Empty datasets must produce valid empty states.

---

# 5. User Experience Requirements

## 5.1 General UX

- Minimize unnecessary navigation.
- Keep primary actions accessible.
- Use consistent card patterns.
- Provide clear visual hierarchy.
- Support loading, empty, success, and error states.
- Avoid excessive information density.

## 5.2 Quick Capture UX

Quick capture should be accessible from the Home dashboard.

The user should be able to:

1. Select an action.
2. Enter the required information.
3. Submit.
4. Receive immediate feedback.
5. Return to the dashboard.

## 5.3 Responsive Design

Although iOS is the primary target, layouts should support:

- iPhone.
- Android phones.
- Tablets where practical.

---

# 6. Non-Functional Requirements

| Category | Requirement |
|---|---|
| Performance | Avoid unnecessary API requests |
| Security | Enforce user-level data isolation |
| Reliability | Handle failed network requests |
| Consistency | Maintain authoritative backend data |
| Maintainability | Modular Flutter architecture |
| Scalability | Pagination and optimized queries |
| Accessibility | Readable contrast and touch targets |
| Precision | Decimal-safe financial values |
| Localization | Indonesian and English readiness |

---

# 7. Technical Requirements

## Frontend

- Flutter
- Dart
- Riverpod
- Repository pattern
- Feature-first architecture
- REST API integration
- Centralized error handling
- Secure authentication storage

## Backend

- Laravel
- REST API
- MariaDB
- LedgerService
- Database transactions
- Idempotency
- Authorization policies

## Recommended Flutter Structure

```text
lib/
├── app/
│   ├── app.dart
│   ├── router.dart
│   └── theme/
│
├── core/
│   ├── api/
│   ├── errors/
│   ├── network/
│   ├── storage/
│   ├── utils/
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
    ├── quick_capture/
    ├── imports/
    ├── notifications/
    ├── analytics/
    └── settings/
```

---

# 8. Development Phases

| Phase | Scope | Status |
|---|---|---|
| Phase 1 | Backend foundation and core modules | Previously implemented |
| Phase 2 | Unified Calendar | Complete |
| Phase 3 | Workout Management | Complete |
| Phase 4 | Advanced Finance | Complete |
| Phase 5 | Quick Capture and Import | Complete |
| Phase 6 | Notifications, Settings, Analytics | Complete |
| Phase 7 | Flutter Frontend Integration | Next |
| Phase 8 | UX and UI Refinement | Planned |
| Phase 9 | End-to-End Testing | Planned |
| Phase 10 | Release Preparation | Planned |

Phase 2–6 are considered implemented and tested based on the current project status. Their implementation should be preserved unless a verified defect requires modification.

---

# 9. Definition of Done

A feature is considered complete when:

- UI implementation is complete.
- API integration works.
- Loading states are implemented.
- Empty states are implemented.
- Error handling is implemented.
- Authorization is respected.
- Automated tests pass.
- Existing features are not broken.
- Documentation is updated.

---

# 10. Product Success Metrics

Potential metrics to evaluate product adoption:

- Daily active usage.
- Task completion rate.
- Weekly workout consistency.
- Financial transaction recording frequency.
- Quick capture usage.
- Calendar engagement.
- Notification engagement.

These metrics should be measured using privacy-conscious, user-consented analytics.

---

# 11. Final Product Direction

LIFETRACK should feel like a unified personal operating system.

It is not simply a combination of a todo application, calendar, gym tracker, and finance application.

Its value comes from connecting these activities into a single, coherent experience.

**LIFETRACK — Life, in Balance.**