import WidgetKit
import SwiftUI

struct CountdownEntry: TimelineEntry {
    let date: Date
    let birthday: Date
    let daysUntil: Int
    let turningAge: Int

    var todayString: String { BirthdayCountdown.tileDateString(for: date) }
}

/// One entry per Chicago midnight for the next 31 days, so the widget
/// flips at midnight Central (not on a 24-hour timer). WidgetKit asks
/// for a fresh timeline when the last entry passes.
struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> CountdownEntry {
        entry(for: BirthdayCountdown.startOfToday())
    }

    func getSnapshot(in context: Context, completion: @escaping (CountdownEntry) -> Void) {
        completion(entry(for: BirthdayCountdown.startOfToday()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CountdownEntry>) -> Void) {
        let cal = BirthdayCountdown.calendar
        var entries: [CountdownEntry] = []
        var day = BirthdayCountdown.startOfToday()
        for _ in 0..<31 {
            entries.append(entry(for: day))
            guard let next = cal.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func entry(for day: Date) -> CountdownEntry {
        let (birthday, daysUntil, turningAge) = BirthdayCountdown.currentBirthday(on: day)
        return CountdownEntry(date: day, birthday: birthday, daysUntil: daysUntil, turningAge: turningAge)
    }
}

struct CountdownWidgetView: View {
    @Environment(\.widgetFamily) private var family
    var entry: CountdownEntry

    var body: some View {
        // Same shape as the MG Holiday widget (v1.1.1): the photo lives in
        // containerBackground, which the system sizes to the tile, and the
        // text VStack is sized to the tile on its own — the photo must NOT
        // drive the content size, or the top and bottom lines get cropped
        // (the Oct 28 CarPlay lesson).
        // NOTE: containerBackgroundRemovable is NOT a View modifier — it
        // belongs on the WidgetConfiguration below (the v1.0.5 lesson).
        Group {
            if family == .systemSmall {
                smallView
            } else {
                mediumView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(for: .widget) {
            ZStack {
                Image(family == .systemSmall
                      ? "BirthdayBGSmall"
                      : "BirthdayBGMedium")
                    .resizable()
                    .scaledToFill()
                LinearGradient(
                    colors: [.black.opacity(0.45), .black.opacity(0.0), .black.opacity(0.55)],
                    startPoint: .top, endPoint: .bottom
                )
            }
        }
        // On the iPhone, tapping the widget opens the app (via the
        // mgbirthdaycountdown:// scheme registered in the app's
        // Info.plist). In CarPlay a tap cannot launch the app unless
        // the app is itself a CarPlay app, which this one is not —
        // there the tile is glance-only, by Apple's design.
        .widgetURL(URL(string: "mgbirthdaycountdown://countdown"))
    }

    /// Small = the Home Screen small tile AND the CarPlay tile.
    /// Fonts are the MG Holiday v1.1.1 sizes (days 14, until-name 10,
    /// date 8), which already prove "UNTIL MICHAEL'S BIRTHDAY" fits:
    /// it shrinks to about 9pt effective instead of wrapping.
    /// One difference from Holiday: the Small background is the full
    /// Mission art, whose "MISSION MG BIRTHDAY" title occupies the
    /// top ~19% of the square. So the top padding is 28 instead of 8,
    /// putting the days line in the empty sky band below the title —
    /// exactly where the web poster draws its own countdown — instead
    /// of colliding with it. Verified with a rendered mockup before
    /// shipping. The credit is baked into the art at the top
    /// ("MIKEGYVER STUDIO"), so no overlay credit is added, and the
    /// bottom padding stays 8: the date sits over the cake stand,
    /// not over a baked credit.
    private var smallView: some View {
        VStack(spacing: 0) {
            if entry.daysUntil == 0 {
                Text("HAPPY")
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .lineLimit(1)
                Text("MICHAEL'S BIRTHDAY")
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            } else {
                Text("\(entry.daysUntil) DAYS")
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text("UNTIL MICHAEL'S BIRTHDAY")
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            Spacer(minLength: 0)
            Text(entry.todayString)
                .font(.system(size: 8, weight: .bold, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .foregroundStyle(.white)
        .shadow(color: .black.opacity(0.6), radius: 3, x: 0, y: 2)
        .padding(.horizontal, 8)
        .padding(.top, 28)
        .padding(.bottom, 8)
    }

    /// Medium: Home-Screen-only (CarPlay never shows it, by Apple's
    /// design). Same Holiday v1.1.1 sizes (days 20, until-name 12,
    /// date 10). The Medium background is a full-bleed 2:1 crop of the
    /// art's sky / Earth / cake band, with the title cropped out — so
    /// no 28pt offset is needed here, and the "MikeGyver Studio"
    /// credit IS overlaid (the crop carries no baked credit).
    private var mediumView: some View {
        VStack(spacing: 2) {
            if entry.daysUntil == 0 {
                Text("HAPPY")
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .lineLimit(1)
                Text("MICHAEL'S BIRTHDAY")
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            } else {
                Text("\(entry.daysUntil) DAYS")
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .lineLimit(1)
                Text("UNTIL MICHAEL'S BIRTHDAY")
                    .font(.system(size: 12, weight: .black, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            Spacer(minLength: 0)
            Text(entry.todayString)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .lineLimit(1)
            Text("MikeGyver Studio")
                .font(.system(size: 8, weight: .semibold, design: .rounded))
                .lineLimit(1)
                .opacity(0.9)
        }
        .foregroundStyle(.white)
        .shadow(color: .black.opacity(0.6), radius: 3, x: 0, y: 2)
        .padding(.horizontal, 12)
        .padding(.top, 12)
        .padding(.bottom, 12)
    }
}

struct MGBirthdayCountdownWidget: Widget {
    let kind = "MGBirthdayCountdownWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            CountdownWidgetView(entry: entry)
        }
        .configurationDisplayName("MG Birthday Countdown")
        .description("Days until Michael's birthday, December 5, with today's date. Flips at midnight Central.")
        // systemSmall is the family CarPlay shows (iOS 26+); systemMedium
        // stays Home-Screen-only by Apple's design, not by this list.
        // This widget IS suitable for the car, so CarPlay is NOT listed
        // in disfavoredLocations — listing it would group the widget
        // in Settings as "not optimized for CarPlay" and disable taps.
        .supportedFamilies([.systemSmall, .systemMedium])
        // WidgetConfiguration modifier, iOS 17 — it must live here, not
        // on the View. False means CarPlay/StandBy do not strip the
        // photo background.
        .containerBackgroundRemovable(false)
    }
}

/// WidgetKit entry point — the extension target has no __swift5_entry
/// without this @main bundle (standing rule from the Oct 18 WidgetKit
/// lesson: altool fails with 90896 otherwise).
@main
struct MGBirthdayWidgetBundle: WidgetBundle {
    var body: some Widget {
        MGBirthdayCountdownWidget()
    }
}
