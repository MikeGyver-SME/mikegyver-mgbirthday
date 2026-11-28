import Foundation

/// Shared countdown logic for the MG Birthday Countdown app + widget.
///
/// Mission MG Birthday: Michael's birthday, December 5, every year.
/// Facts from the web poster (https://www.webhtml5.info/mission-mg-birthday/):
/// born Friday, December 5, 1958 at 7:19 PM CST, on Mom's 24th birthday.
/// So Dec 5, 2026 is the 68th birthday (a Saturday); Dec 5, 2027 is 69.
///
/// Rules, copied from the MG Holiday Countdown (ThanksgivingCountdown):
/// - The countdown runs in America/Chicago and flips at midnight Central.
///   Calendar.startOfDay in the Chicago time zone handles DST days;
///   nothing here assumes 24-hour days.
/// - On the day itself the tile reads HAPPY MICHAEL'S BIRTHDAY.
/// - After Dec 5 the tile rolls to Dec 5 next year, so it never goes stale.
public enum BirthdayCountdown {

    public static let chicago = TimeZone(identifier: "America/Chicago")!

    public static var calendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = chicago
        return cal
    }

    /// The next December 5 on or after the given start-of-day, plus whole
    /// days until it. daysUntil == 0 means today IS the birthday.
    /// The age he turns on that birthday: year - 1958.
    public static func currentBirthday(on day: Date) -> (date: Date, daysUntil: Int, turningAge: Int) {
        let year = calendar.component(.year, from: day)
        var birthday = calendar.date(from: DateComponents(year: year, month: 12, day: 5))!
        var days = calendar.dateComponents([.day], from: day, to: birthday).day ?? 0
        if days < 0 {
            birthday = calendar.date(from: DateComponents(year: year + 1, month: 12, day: 5))!
            days = calendar.dateComponents([.day], from: day, to: birthday).day ?? 0
        }
        let turningAge = calendar.component(.year, from: birthday) - 1958
        return (birthday, days, turningAge)
    }

    public static func startOfToday() -> Date {
        calendar.startOfDay(for: Date())
    }

    /// "SAT 11-28-2026" — matches the MG Holiday tile's date line.
    public static func tileDateString(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeZone = chicago
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "EEE MM-dd-yyyy"
        return formatter.string(from: date).uppercased()
    }

    /// "Saturday, December 5, 2026".
    public static func longDateString(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeZone = chicago
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "EEEE, MMMM d, yyyy"
        return formatter.string(from: date)
    }
}
