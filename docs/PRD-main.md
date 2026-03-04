# Product Requirements Document

# Inner Flow

**Taoist Energy Practices Companion App**

- **Platform:** iOS (iPhone & iPad)
- **Design Language:** Liquid Glass (iOS 26)
- **Version:** 1.1
- **Date:** March 2026
- **Author:** Aymeric

---

## 1. Product Overview

Inner Flow is a personal iOS app that guides the user through Taoist energy practices based on Mantak Chia's system. The app provides structured timed sessions (morning, reset, evening) and individual exercise access, all running locally on-device with no backend, no notifications, no analytics, and no accounts.

Exercise and session content is managed via a Google Sheet and synced to the app on launch when internet is available. The app works fully offline using cached data.

The visual design follows Apple's Liquid Glass design language introduced in iOS 26, using frosted translucent surfaces, depth layering, and native SwiftUI components that adopt the aesthetic automatically.

---

## 2. Goals & Non-Goals

### Goals

- Provide a simple, distraction-free timer for guided energy practice sessions
- Offer curated session presets (Morning, Reset, Evening) with sensible default durations drawn from the source material
- Allow browsing and launching any individual exercise independently
- Let the user adjust exercise duration with a gestural swipe (flick up/down) before or during a session
- Deliver a calm, encouraging experience with a completion message and clean return to home
- Manage all content (exercises, sessions, messages) from a Google Sheet — no app rebuild needed to update content
- Work fully offline using locally cached data, syncing when connectivity is available

### Non-Goals (v1)

- No user accounts or authentication
- No push notifications or reminders
- No analytics, tracking, or telemetry
- No custom backend (reads from a published Google Sheet only)
- No streaks, gamification, or social features
- No audio or video guidance (text-only for v1)

---

## 3. Information Architecture

The app uses a two-tab navigation model anchored by a bottom tab bar (Liquid Glass styled).

| Tab | Label | Purpose |
|-----|-------|---------|
| 1 | Sessions | Launch curated multi-exercise sessions (Morning, Reset, Evening) |
| 2 | Exercises | Browse all 6 exercises alphabetically and launch individually |

---

## 4. Content Model — Exercises

The app includes the following 6 exercises sourced from the Mantak Chia reference document. Each exercise has a name, a description, step-by-step instructions, and a default duration.

| Exercise | Default Duration | Description |
|----------|-----------------|-------------|
| Belly Breathing | 5 min | Foundation breathing into the lower belly to build energy reserves at the Dan Tien and calm the nervous system. |
| The Big Draw | 2 min | Emergency full-body contraction technique to pump intense sexual energy upward from the base to the crown. |
| The Inner Smile | 5 min | Direct warm, smiling energy inward to each organ, refining raw energy into nourishing vitality. |
| The Microcosmic Orbit | 15 min | Circulate energy in a loop up the spine and down the front channel. Chia's signature technique. |
| The Six Healing Sounds | 5 min | Six sub-vocal sounds paired with organs to release stuck emotional energy (fear, anger, grief, etc.). |
| Testicular / Ovarian Breathing | 10 min | Draw sexual energy upward from the genitals breath by breath, like sipping through a straw. |

---

## 5. Session Presets

Each preset is a curated sequence of exercises with default durations. The user can adjust timing per exercise before starting or during the session.

### Morning Routine (default: ~25 min)

| Order | Exercise | Default Duration |
|-------|----------|-----------------|
| 1 | The Inner Smile | 5 min |
| 2 | Belly Breathing | 3 min |
| 3 | Testicular / Ovarian Breathing | 7 min |
| 4 | The Microcosmic Orbit | 10 min |

### Reset (default: ~10 min)

A mid-day recalibration session for when feeling scattered, tense, or after arousal.

| Order | Exercise | Default Duration |
|-------|----------|-----------------|
| 1 | Belly Breathing | 3 min |
| 2 | Testicular / Ovarian Breathing | 5 min |
| 3 | The Microcosmic Orbit | 5 min |

### Evening Routine (default: ~10 min)

Process the day and settle energy before sleep.

| Order | Exercise | Default Duration |
|-------|----------|-----------------|
| 1 | The Inner Smile | 5 min |
| 2 | The Six Healing Sounds | 5 min |

**Closing step (all sessions):** After the last exercise, a 1-minute closing period labeled "Hands on Dan Tien — Breathe gently to store energy" plays automatically. This is not a separate exercise the user selects; it is appended to every session as a wind-down.

---

## 6. User Flows

### 6.1 — Launch a Session (Tab 1)

- **Home (Sessions tab):** Three cards displayed — Morning, Reset, Evening — each showing the session name, total default duration, and number of exercises.
- **Tap a card:** Opens a Session Detail screen showing the ordered list of exercises with their default durations. Each exercise row has a swipeable duration control (see Section 7).
- **Tap "Start Session":** Enters the active session flow (see 6.3).

### 6.2 — Launch an Exercise (Tab 2)

- **Home (Exercises tab):** Alphabetical list of all 6 exercises. Each row shows the name and default duration.
- **Tap an exercise:** Opens an Exercise Detail screen with the full description, step-by-step instructions, and a swipeable duration control.
- **Tap "Start":** Launches a single-exercise session (same session UI, just one exercise + closing step).

### 6.3 — Active Session

The active session screen displays one exercise at a time with the following layout:

- **Top area:** Exercise name, step-by-step instructions (scrollable), and current step indicator (e.g. "2 of 4").
- **Center:** Circular countdown timer showing remaining time for the current exercise. The user can flick up/down on the timer to add or subtract 1 minute (see Section 7).
- **Bottom:** A back button (top-left corner) to exit the session (triggers confirmation dialog).
- **Transition:** When an exercise timer ends, the app auto-advances to the next exercise with a brief transition animation. After the closing step, it moves to the completion screen.

### 6.4 — Session Completion

- **Completion screen:** A centered encouraging message (short, randomized from a curated list) and a single button labeled "Done".
- **Tap "Done":** Returns to the Home screen (whichever tab was last active).

### 6.5 — Cancel a Session (Back Button)

- **Tap back button during session:** A confirmation dialog appears: "End session? Your progress won't be saved." with two actions: "Cancel" (dismiss dialog, resume timer) and "End Session" (return to Home).
- **Rationale:** Prevents accidental exits. The timer pauses while the dialog is visible.

---

## 7. Duration Adjustment Gesture

The user can modify exercise duration using a vertical swipe (flick) on the timer circle:

- **Flick up:** Adds 1 minute to the current exercise timer.
- **Flick down:** Subtracts 1 minute (minimum 1 minute).
- **Visual feedback:** A brief animation and haptic tap confirms the adjustment. The timer value updates immediately.
- **Availability:** This gesture works both on the Session Detail screen (before starting) and during the active session.

---

## 8. Encouraging Messages

On session completion, one message is selected at random from this curated list (managed in the Google Sheet, expandable at any time):

| # | Message |
|---|---------|
| 1 | Energy flows where attention goes. Well done. |
| 2 | You showed up for yourself today. That's what matters. |
| 3 | Still mind, strong body. Keep going. |
| 4 | The orbit is open. Carry this feeling forward. |
| 5 | Gentle and consistent. You're building something real. |
| 6 | Your energy is yours. You chose well today. |
| 7 | Breathe. Smile. You're exactly where you need to be. |
| 8 | One session at a time. The path is the practice. |

---

## 9. Design & UI Guidelines

- **Liquid Glass:** Use native SwiftUI components on iOS 26. Navigation bars, tab bars, and modals will adopt the frosted glass aesthetic automatically. Use .glassEffect modifier where available for custom surfaces.
- **Color palette:** Neutral, calming tones. Deep navy/charcoal for text, soft indigo accents for interactive elements, translucent backgrounds. No bright or saturated colors.
- **Typography:** SF Pro (system default). Large titles for screen headers. Body text for instructions. Monospaced or rounded style for the timer digits.
- **Responsiveness:** Use SwiftUI adaptive layouts (GeometryReader, flexible frames, dynamic type support). The app must look correct on all iPhone sizes and iPad in both portrait and landscape.
- **Animations:** Subtle, calming transitions between exercises. Timer countdown should feel smooth (not jarring). Completion screen fades in gently.
- **Accessibility:** Support Dynamic Type, VoiceOver labels on all interactive elements, and sufficient contrast ratios per WCAG AA.

---

## 10. Data Layer Architecture

### 10.1 — Content Source: Google Sheets

All app content (exercises, sessions, encouraging messages) is managed in a single Google Sheet with three tabs, published to the web as CSV. This means content can be updated without rebuilding the app.

#### Google Sheet Structure

**Tab 1: "Exercises"**

| Column | Type | Description |
|--------|------|-------------|
| id | String | Unique identifier (e.g. "belly_breathing") |
| name | String | Display name (e.g. "Belly Breathing") |
| description | String | Short description shown in lists and detail screens |
| steps | String | Step-by-step instructions, separated by `\|` pipe character |
| defaultDuration | Integer | Default duration in seconds (e.g. 300 for 5 min) |

**Tab 2: "Sessions"**

| Column | Type | Description |
|--------|------|-------------|
| sessionId | String | Unique session identifier (e.g. "morning") |
| sessionName | String | Display name (e.g. "Morning Routine") |
| sessionSubtitle | String | Short description of when to use it |
| exerciseId | String | References an exercise id from the Exercises tab |
| order | Integer | Position in the session sequence (1, 2, 3...) |
| duration | Integer | Duration in seconds for this exercise in this session |

**Tab 3: "Messages"**

| Column | Type | Description |
|--------|------|-------------|
| id | Integer | Unique message number |
| text | String | The encouraging message text |

Each tab is published separately via File → Share → Publish to web → CSV, producing one URL per tab.

### 10.2 — Data Sync Strategy

The app uses a three-tier fallback system:

| Priority | Source | When Used |
|----------|--------|-----------|
| 1 | Google Sheet (live CSV) | On app launch when internet is available |
| 2 | Local cache (JSON file) | When offline, or if fetch fails |
| 3 | Bundled default (JSON file in app bundle) | First launch with no internet, or if cache is corrupted |

**Sync behavior:**
- On every app launch, the app attempts to fetch all three CSV URLs simultaneously using URLSession
- If successful, the CSV is parsed into model objects and the result is saved as a JSON file in the app's Documents directory (overwriting the previous cache)
- If any fetch fails (no internet, timeout, error), the app silently falls back to the local cache
- If no cache exists (first-ever launch with no internet), the app loads from a bundled `default-data.json` included in the app bundle
- The bundled default contains the exact same data as the initial Google Sheet — it's the safety net

**No loading spinner:** Data sync happens in the background. The app always launches instantly using the best available data. If fresh data arrives after the UI has loaded, the models update and SwiftUI reactivity handles the rest.

### 10.3 — Data Models

| Entity | Fields | Source |
|--------|--------|--------|
| Exercise | id: String, name: String, description: String, steps: [String], defaultDuration: Int | Google Sheet "Exercises" tab |
| SessionPreset | id: String, name: String, subtitle: String, exercises: [(exerciseId: String, duration: Int)] | Google Sheet "Sessions" tab (grouped by sessionId) |
| EncouragingMessage | id: Int, text: String | Google Sheet "Messages" tab |

### 10.4 — DataService

A single `DataService` class (ObservableObject) manages all data operations:

- `loadData()` — called on app launch. Tries CSV fetch, falls back to cache, then to bundled default.
- `fetchFromGoogleSheets()` — async. Fetches all 3 CSV URLs, parses with a simple CSV parser (no external library needed), returns model arrays.
- `saveToCache(_ data: AppData)` — encodes models to JSON, writes to Documents directory.
- `loadFromCache() -> AppData?` — reads and decodes cached JSON.
- `loadBundledDefault() -> AppData` — reads the bundled `default-data.json` from the app bundle.

Published properties: `exercises: [Exercise]`, `sessions: [SessionPreset]`, `messages: [EncouragingMessage]`

The DataService is injected into the SwiftUI environment at app launch so all views can access it.

---

## 11. Technical Stack

| Layer | Technology | Notes |
|-------|-----------|-------|
| Language | Swift 6 | Latest stable version |
| UI Framework | SwiftUI | Liquid Glass requires iOS 26 SDK |
| IDE | Xcode 26 + VS Code with Claude Code | Code in VS Code, build/deploy in Xcode |
| Navigation | TabView + NavigationStack | Native SwiftUI navigation |
| Timer | TimelineView or Timer publisher | Smooth countdown rendering |
| Networking | URLSession | Fetches published Google Sheet CSVs on launch |
| Data Parsing | Custom CSV parser | Simple string splitting, no external dependencies |
| Local Cache | JSON file in Documents directory | FileManager + JSONEncoder/Decoder |
| Bundled Fallback | default-data.json in app bundle | Safety net for first launch offline |
| Deployment | Sideloaded via Xcode (free Apple ID) | 7-day signing, re-deploy as needed |
| Min. Target | iOS 26 | Required for Liquid Glass |

---

## 12. Suggested File Structure

```
InnerFlow/
├── InnerFlowApp.swift              — App entry point, TabView setup, DataService injection
├── Models/
│   ├── Exercise.swift              — Exercise data model (Codable)
│   ├── SessionPreset.swift         — Session preset data model (Codable)
│   ├── EncouragingMessage.swift    — Message data model (Codable)
│   └── AppData.swift               — Wrapper struct holding all data (Codable)
├── Services/
│   ├── DataService.swift           — Fetch, parse, cache, fallback logic
│   ├── CSVParser.swift             — Lightweight CSV string parser
│   └── GoogleSheetsConfig.swift    — Published CSV URLs (single place to update)
├── Views/
│   ├── Sessions/
│   │   ├── SessionsTabView.swift   — List of 3 session cards
│   │   └── SessionDetailView.swift — Exercise list with durations before starting
│   ├── Exercises/
│   │   ├── ExercisesTabView.swift  — Alphabetical list of all exercises
│   │   └── ExerciseDetailView.swift — Full description + start button
│   ├── ActiveSession/
│   │   ├── ActiveSessionView.swift — Timer, instructions, step indicator
│   │   ├── TimerCircleView.swift   — Circular countdown with swipe gesture
│   │   └── CompletionView.swift    — Encouraging message + Done button
│   └── Components/
│       ├── DurationAdjuster.swift  — Reusable flick-to-adjust component
│       └── ConfirmationDialog.swift — Reusable exit confirmation
├── Resources/
│   └── default-data.json           — Bundled fallback data
└── Assets.xcassets                 — App icon, accent color
```

---

## 13. Google Sheet URLs Configuration

The app stores the three published CSV URLs in `GoogleSheetsConfig.swift`:

```swift
enum GoogleSheetsConfig {
    static let exercisesURL = "https://docs.google.com/spreadsheets/d/SHEET_ID/gviz/tq?tqx=out:csv&sheet=Exercises"
    static let sessionsURL  = "https://docs.google.com/spreadsheets/d/SHEET_ID/gviz/tq?tqx=out:csv&sheet=Sessions"
    static let messagesURL  = "https://docs.google.com/spreadsheets/d/SHEET_ID/gviz/tq?tqx=out:csv&sheet=Messages"
}
```

Replace `SHEET_ID` with the actual Google Sheet ID after publishing.

---

## 14. Scope & Future Considerations

### v1 Scope (This Document)

Everything described above: a minimal, functional, beautiful timer app with Google Sheets as a content source, local caching, and offline support. No persistent user data, no settings beyond duration adjustment.

### Potential v2 Features

- Session history / practice log stored locally with SwiftData
- Custom session builder (pick your own exercise sequence)
- Customizable default durations saved in UserDefaults
- Ambient background sounds (bowl chime, nature sounds)
- Haptic patterns for breathing rhythm guidance
- Apple Watch companion for wrist-based timer
- Widget for quick-launching a session from the home screen
- Pull-to-refresh for manual content sync

---

## 15. Success Criteria

This is a personal-use app. Success means:

- The app launches instantly using cached or bundled data, regardless of connectivity
- Fresh content from Google Sheets syncs silently on launch when online
- Updating the Google Sheet changes app content without rebuilding or redeploying
- Sessions flow smoothly from exercise to exercise with accurate timers
- Duration adjustment feels natural and responsive via the swipe gesture
- The exit confirmation prevents accidental session loss
- The Liquid Glass aesthetic feels calm, native, and premium
- The full app can be built and sideloaded via Xcode with a free Apple ID
