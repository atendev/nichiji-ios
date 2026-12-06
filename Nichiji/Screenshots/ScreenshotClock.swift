#if SCREENSHOTS
import Foundation

/*--------------------------------clock---------------------------------------*/

/// A clock stopped at 9:41 on Tuesday 8 December 2026, so streaks, due counts and dates match on every run.
struct FixedDayProvider: DayProvider {
    let calendar: Calendar
    let now: Date

    init() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo") ?? .gmt
        calendar.locale = Locale(identifier: "en_US")
        let components = DateComponents(year: 2026, month: 12, day: 8, hour: 9, minute: 41)
        self.calendar = calendar
        self.now = calendar.date(from: components) ?? Date(timeIntervalSince1970: 0)
    }

    func calendarDay(for date: Date) -> String {
        format(date, "yyyy-MM-dd")
    }

    func nextMidnight(after date: Date) -> Date {
        let startOfDay = calendar.startOfDay(for: date)
        return calendar.date(byAdding: .day, value: 1, to: startOfDay) ?? date.addingTimeInterval(86400)
    }

    /// Formats a date in the fixed calendar, locale and time zone.
    func format(_ date: Date, _ pattern: String) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = calendar.locale
        formatter.dateFormat = pattern
        return formatter.string(from: date)
    }
}
#endif
