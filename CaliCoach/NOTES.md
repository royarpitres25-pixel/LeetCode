# CaliCoach — notes

SwiftUI iPhone app (iOS 18+, no third-party dependencies) that assesses your calisthenics level, builds a 3- or 5-day plan, and guides each workout with an animated coach.

## Open topics ("we will discuss this later")

### Reminders vs. alarms
**What's built:** standard local notifications (`Models/NotificationScheduler.swift`).
- One repeating notification for each training weekday at the chosen time.
- One weekly weigh-in notification on the chosen day and time.
- Both are rescheduled whenever the schedule, reminder settings or level change.

**Not built yet: real alarms.** A notification is a banner. It respects Silent mode and Focus, and it is easy to miss. If reminders should behave like the Clock app, with a full-screen alert, sound through Silent mode and snooze, the options are:

| Option | Pros | Cons |
|---|---|---|
| **AlarmKit** (iOS 26+) | Real system alarms: Lock Screen and Dynamic Island UI, rings through Silent/Focus, snooze | Requires raising the deployment target to iOS 26 (or `if #available`), plus a separate permission prompt |
| Time-sensitive notifications | Break through Focus, small change | Still a banner; needs the Time Sensitive entitlement |
| Critical alerts | Ring through Silent | Needs a special Apple entitlement, rarely approved for fitness apps |

Recommendation: AlarmKit behind `if #available(iOS 26, *)`, with notifications as the fallback. The Settings screen and onboarding already show "Alarms — Coming soon" as the placeholder.

Questions to decide:
- Should alarms be opt-in per day, or follow all training days?
- Snooze length?
- Should tapping the alarm open straight into today's workout?
- Should missed workouts trigger a follow-up nudge?

### Other things worth discussing
- **Units:** metric only (cm/kg). Add imperial (ft-in/lb) as a setting?
- **Animations:** the coach is drawn in code (`Figure/`), 39 exercises in total. The keyframes are authored as a side view; `Body3D.swift` lifts them into 3D, so any camera angle can be rendered. Each exercise shows two angles (`AnimationKind.views`): the main view, plus a corner inset you tap to swap. Pull-ups are shown from the back. You can drag to rotate and double-tap to reset. Both coaches are styled after the reference characters: him barefoot in navy striped shorts with navy hair; her in a black sports bra and leggings with brown wavy hair and freckles. Higgsfield AI video clips (option explored Dec 2026) would match the art exactly but need paid credits: about 35 credits per 5-second clip, ~156 clips.
- **Demos:** every exercise has a "Watch demo" button that opens a YouTube search for "<exercise> proper form tutorial". It's a search, not a fixed video, so it never breaks.
- **Level-up:** the Report shows a "Move up" button once 70% of plan exercises reach the next level. Should it level up automatically instead?
- **Progression:** a target increases by +1 rep / +5 s when every set hits target. Should this be tuned per exercise?
- **Data:** stored locally in `Documents/calicoach.json` and `profile.jpg`. Add iCloud sync or Apple Health export (weight, workouts)?
- **Rep counting:** reps auto-count at the coach's pace, and the user confirms the real number at the end of each main set. Motion-based counting (Core Motion/Vision) is a possible upgrade.

## Build & run
Open `CaliCoach.xcodeproj` in Xcode and run the `CaliCoach` scheme on an iPhone simulator or device. Before running on a real iPhone, set your Team under Signing & Capabilities.

DEBUG-only launch arguments (Edit Scheme → Arguments):
- `-reset`: wipe all data and start onboarding again
- `-seedDemo`: fake profile plus 6 weeks of workouts and weigh-ins, to try the Report graphs
- `-gallery`: preview every exercise animation (male/female)

## Layout
- `Models/`: data types, exercise library, plan builder, `AppStore` (persistence, PRs, progression), notifications
- `Figure/`: rig, poses and animations for the animated coach
- `Views/Onboarding`: first-run flow (body → BMI → strength test → skills → level → frequency → days → reminders → weigh-in)
- `Views/Home`: today's plan, week strip, menu (Report / Measurements / Settings), profile avatar
- `Views/Workout`: exercise screen (timer or rep counter, Skip / Pause / Done, rep confirmation), break screen (Skip / Pause / +10 sec), summary
- `Views/Report`: overall level, per-exercise levels, touchable progress graph, personal record
- `Views/MeasurementsView`, `SettingsView`, `ProfileView`
