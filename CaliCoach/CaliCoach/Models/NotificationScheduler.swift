import UserNotifications

/// Local notifications for workout days and the weekly weigh-in.
/// Alarm-style reminders (AlarmKit) are still to be designed — see NOTES.md.
enum NotificationScheduler {
    @discardableResult
    static func requestAuthorization() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    static func clear() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    static func reschedule(profile: UserProfile, dayTitles: [Int: String]) {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        let r = profile.reminders

        if r.workoutEnabled {
            for weekday in profile.schedule.weekdays {
                let content = UNMutableNotificationContent()
                content.title = "Time to train"
                content.body = "Today's session: \(dayTitles[weekday] ?? "Workout"). Warm-up is ready when you are."
                content.sound = .default
                var when = DateComponents()
                when.weekday = weekday
                when.hour = r.workoutHour
                when.minute = r.workoutMinute
                let trigger = UNCalendarNotificationTrigger(dateMatching: when, repeats: true)
                center.add(UNNotificationRequest(identifier: "workout-\(weekday)", content: content, trigger: trigger))
            }
        }

        if r.weighInEnabled {
            let content = UNMutableNotificationContent()
            content.title = "Weekly weigh-in"
            content.body = "Step on the scale and log your weight in Measurements."
            content.sound = .default
            var when = DateComponents()
            when.weekday = r.weighInWeekday
            when.hour = r.weighInHour
            when.minute = r.weighInMinute
            let trigger = UNCalendarNotificationTrigger(dateMatching: when, repeats: true)
            center.add(UNNotificationRequest(identifier: "weigh-in", content: content, trigger: trigger))
        }
    }
}
