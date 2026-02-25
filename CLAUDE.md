# ScreenTime

An iOS app for tracking and setting goals around daily screen time and device pickups. Built with Apple's native ScreenTime APIs.

## Requirements

- macOS 14+ (Sonoma or later)
- Xcode 15+
- iOS 17+ deployment target
- Apple Developer account with ScreenTime/FamilyControls entitlement

> **Note:** This project uses Apple-restricted entitlements (`com.apple.developer.family-controls`). The entitlement must be granted by Apple via a capabilities request before the app can be submitted to the App Store or run on a physical device outside of development.

## Project Structure

```
ScreenTime/
├── ScreenTimeApp/
│   └── ScreenTimeApp.swift        # App entry point, SwiftData ModelContainer setup
├── Models/
│   ├── DailyRecord.swift          # SwiftData model: daily screen time + pickup count
│   └── Goal.swift                 # SwiftData model: user-defined screen time goals
├── Services/
│   ├── ScreenTimeManager.swift    # FamilyControls authorization
│   ├── DeviceActivityService.swift # DeviceActivity monitoring (daily schedule)
│   └── RecordStore.swift          # SwiftData query helpers
└── Views/
    ├── ContentView.swift           # Root view
    ├── MainTabView.swift           # Tab bar (Dashboard / Trends / Goals)
    ├── DashboardView.swift         # Today's stats + weekly bar chart
    ├── TrendsView.swift            # Historical trends
    ├── GoalsView.swift             # Goal management (add/delete/toggle)
    ├── OnboardingView.swift        # First-launch authorization flow
    └── Components/
        └── GoalProgressBar.swift   # Reusable progress bar component

ScreenTimeWidget/
├── ScreenTimeWidget.swift          # WidgetKit timeline provider + views (small & medium)
└── ScreenTimeWidgetBundle.swift    # Widget bundle entry point

ScreenTime.xcodeproj/
└── project.pbxproj                 # Xcode project file
```

## Key Technologies

| Technology | Usage |
|---|---|
| SwiftUI | All UI, including widgets |
| SwiftData | Persistence for `DailyRecord` and `Goal` models |
| FamilyControls | Screen time authorization (`AuthorizationCenter`) |
| DeviceActivity | Monitoring daily screen time intervals and pickups |
| WidgetKit | Home screen widget (small + medium sizes) |

## App Group

The main app and the widget share data via a SwiftData `ModelContainer` configured with the App Group:

```
group.com.screentime.app
```

Both `ScreenTimeApp.swift` and `ScreenTimeWidget.swift` use this identifier for `ModelConfiguration`.

## Building

Open `ScreenTime.xcodeproj` in Xcode and build the `ScreenTime` scheme:

```bash
xcodebuild -project ScreenTime.xcodeproj \
           -scheme ScreenTime \
           -destination 'platform=iOS Simulator,name=iPhone 16' \
           build
```

## Running Tests

```bash
xcodebuild test \
           -project ScreenTime.xcodeproj \
           -scheme ScreenTime \
           -destination 'platform=iOS Simulator,name=iPhone 16'
```

## Linting

If [SwiftLint](https://github.com/realm/SwiftLint) is installed:

```bash
swiftlint lint --path ScreenTime/
```

Install via Homebrew: `brew install swiftlint`

## Data Models

### `DailyRecord`
- `date: Date` — normalized to start of day (unique)
- `totalScreenTimeMinutes: Int`
- `pickupCount: Int`
- `lastUpdated: Date`

### `Goal`
- `typeRawValue: String` — one of `daily_screen_time`, `daily_pickups`, `weekly_screen_time`, `weekly_pickups` (unique)
- `targetValue: Int` — minutes (for screen time) or count (for pickups)
- `isEnabled: Bool`
- `createdAt: Date`

## Widget

The widget refreshes every 15 minutes and reads today's `DailyRecord` and the active daily pickups `Goal` from the shared App Group container. Supports `.systemSmall` and `.systemMedium` families.

## Entitlements

| Entitlement | Target |
|---|---|
| `com.apple.developer.family-controls` | ScreenTime (main app) |
| App Groups (`group.com.screentime.app`) | ScreenTime + ScreenTimeWidget |
