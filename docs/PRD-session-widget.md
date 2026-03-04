# PRD — Session Widget

**Feature:** Live Activity — Active Session Progress
**Branch:** `feature/session-widget`
**Parent PRD:** [InnerFlow-PRD.md](./InnerFlow-PRD.md)
**Status:** Draft
**Date:** March 2026
**Author:** Aymeric

---

## 1. Overview

When a user starts a session in InnerFlow, the phone screen may lock or the user may switch apps. Currently there is no way to glance at progress without reopening the app. This feature adds a **Live Activity** (Dynamic Island + Lock Screen) that displays:

- Current exercise name
- Time remaining on the current exercise
- Session progress (exercise N of M)

This gives the user ambient awareness of their session without breaking the meditative flow by requiring them to unlock and open the app.

---

## 2. Goals & Non-Goals

### Goals

- Show live session progress on the Lock Screen during an active session
- Show the current exercise name and countdown timer in the Dynamic Island (compact + expanded states)
- Deep-link back into the active session when the user taps the Live Activity
- Automatically end the Live Activity when the session completes or is dismissed

### Non-Goals

- No Home Screen widget (future v2)
- No Apple Watch complication (future)
- No interactive controls inside the Live Activity (pause/skip) — read-only display

---

## 3. Platform Requirements

| Requirement | Value |
|-------------|-------|
| Minimum iOS | iOS 16.2 (ActivityKit / Live Activities) |
| Target iOS | iOS 26 |
| ActivityKit | Yes — Live Activity (lock screen + Dynamic Island) |
| WidgetKit | Not required for v1 |
| New Xcode target | `InnerFlowWidgets` (Widget Extension) |

---

## 4. Data Model — Activity Attributes

New file: `InnerFlow/Models/SessionActivityAttributes.swift` (shared between app and widget extension).

```swift
import ActivityKit

struct SessionActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var exerciseName: String    // "Belly Breathing"
        var exerciseIndex: Int      // 0-based current exercise
        var totalExercises: Int     // total in session
        var timerEnd: Date          // absolute end time for the current exercise
    }

    let sessionName: String         // "Morning Routine"
}
```

Using `timerEnd: Date` (instead of raw remaining seconds) enables native `Text(.timer)` countdown in the widget — the OS renders the ticking without any app involvement.

---

## 5. UI Specification

### 5.1 Dynamic Island — Compact (pill)

```
[icon]  Belly Breathing  |  2:34
```
- Leading: SF Symbol `figure.mind.and.body`
- Trailing: exercise name (truncated) + live countdown

### 5.2 Dynamic Island — Expanded

```
┌──────────────────────────────────┐
│  Morning Routine                 │
│  Belly Breathing          2:34   │
│  ●●●○○  Exercise 2 of 5          │
└──────────────────────────────────┘
```
- Session name header
- Exercise name + `Text(.timer)` countdown
- Dot progress indicator (filled = completed, active = current, empty = upcoming)

### 5.3 Lock Screen Banner

```
┌──────────────────────────────────┐
│  InnerFlow — Morning Routine     │
│  Belly Breathing          2:34   │
│  Exercise 2 of 5                 │
└──────────────────────────────────┘
```

---

## 6. App Integration

### Files to modify

| File | Change |
|------|--------|
| `InnerFlow/Views/ActiveSession/ActiveSessionView.swift` | Start / update / end Live Activity via `SessionViewModel` |
| `InnerFlow/InnerFlowApp.swift` | Register `innerflow://` URL scheme; handle `.onOpenURL` |
| `InnerFlow.xcodeproj/project.pbxproj` | Add `InnerFlowWidgets` widget extension target |

### SessionViewModel additions

```swift
// New stored property
var activity: Activity<SessionActivityAttributes>?

// On session start
func startLiveActivity(preset: SessionPreset, item: SessionItem, index: Int) {
    let attributes = SessionActivityAttributes(sessionName: preset.name)
    let state = SessionActivityAttributes.ContentState(
        exerciseName: item.exercise.name,
        exerciseIndex: index,
        totalExercises: items.count,
        timerEnd: Date().addingTimeInterval(Double(item.duration))
    )
    activity = try? Activity.request(
        attributes: attributes,
        contentState: state,
        pushType: nil
    )
}

// On exercise transition
func updateLiveActivity(item: SessionItem, index: Int) async {
    let state = SessionActivityAttributes.ContentState(
        exerciseName: item.exercise.name,
        exerciseIndex: index,
        totalExercises: items.count,
        timerEnd: Date().addingTimeInterval(Double(item.duration))
    )
    await activity?.update(using: state)
}

// On session end or dismissal
func endLiveActivity() async {
    await activity?.end(dismissalPolicy: .immediate)
}
```

---

## 7. New Files

| File | Purpose |
|------|---------|
| `InnerFlow/Models/SessionActivityAttributes.swift` | Shared `ActivityAttributes` struct (app + extension) |
| `InnerFlowWidgets/InnerFlowWidgets.swift` | Widget extension entry point (`@main`) |
| `InnerFlowWidgets/LiveActivityView.swift` | Dynamic Island + lock screen SwiftUI views |
| `InnerFlowWidgets/Info.plist` | Widget extension plist |

---

## 8. Deep Link

Add to main app `Info.plist`:
```xml
<key>NSSupportsLiveActivities</key>
<true/>
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleURLSchemes</key>
    <array><string>innerflow</string></array>
  </dict>
</array>
```

Live Activity taps set `widgetURL(URL(string: "innerflow://active-session")!)`.
`InnerFlowApp.swift` handles `.onOpenURL` to bring the active session to the foreground.

---

## 9. Permissions & Entitlements

No special entitlements required. `NSSupportsLiveActivities: YES` in the main app's `Info.plist` is sufficient.

---

## 10. Testing Checklist

- [ ] Start any session preset → Live Activity appears on lock screen
- [ ] Lock phone → Dynamic Island compact view shows exercise name + countdown
- [ ] Long-press Dynamic Island → expanded view shows session name, exercise, progress dots
- [ ] Wait for exercise to auto-advance → Live Activity updates with new name + reset timer
- [ ] Complete session → Live Activity dismisses automatically
- [ ] Exit session mid-way (back button) → Live Activity dismisses
- [ ] Tap Live Activity banner → app opens to active session

---

## 11. Out of Scope (Future)

- Pause/resume controls inside Dynamic Island
- Apple Watch complication
- Home Screen / Lock Screen WidgetKit widget
- Widget for launching a new session from the home screen
