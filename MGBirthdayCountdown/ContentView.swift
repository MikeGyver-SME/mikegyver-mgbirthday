import SwiftUI

/// The app view for Mission MG Birthday.
///
/// Deliberately NOT the MG Holiday full-screen overlay. Holiday's art is
/// a scene with no baked title, so big text over it works. This art
/// already carries its own "MISSION MG BIRTHDAY" title across the top,
/// and a full-screen scaledToFill would crop the M and the Y off it
/// (phone screens are narrower than the art). So the art is shown whole,
/// scaledToFit, and the countdown + mission facts sit below it on the
/// same dark navy as the web poster. Nothing is cropped, nothing collides.
struct ContentView: View {
    @State private var today = BirthdayCountdown.startOfToday()

    private var birthday: Date { BirthdayCountdown.currentBirthday(on: today).date }
    private var daysUntil: Int { BirthdayCountdown.currentBirthday(on: today).daysUntil }
    private var turningAge: Int { BirthdayCountdown.currentBirthday(on: today).turningAge }

    var body: some View {
        ZStack {
            Color(red: 0.01, green: 0.04, blue: 0.09)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 16) {
                    Image("BirthdayBGSmall")
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .padding(.horizontal, 12)
                        .padding(.top, 12)

                    VStack(spacing: 8) {
                        if daysUntil == 0 {
                            Text("HAPPY")
                                .font(.system(size: 48, weight: .black, design: .rounded))
                            Text("MICHAEL'S BIRTHDAY")
                                .font(.system(size: 28, weight: .black, design: .rounded))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                            Text("Turns \(turningAge) today!")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundStyle(Color(red: 1.0, green: 0.81, blue: 0.45))
                        } else {
                            Text("\(daysUntil) DAYS")
                                .font(.system(size: 56, weight: .black, design: .rounded))
                            Text("UNTIL MICHAEL'S BIRTHDAY")
                                .font(.system(size: 24, weight: .black, design: .rounded))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                            Text("Turns \(turningAge) · \(BirthdayCountdown.longDateString(for: birthday))")
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .opacity(0.85)
                        }
                    }
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.6), radius: 4, x: 0, y: 2)
                    .padding(.horizontal, 20)

                    VStack(spacing: 6) {
                        Text(BirthdayCountdown.tileDateString(for: today))
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                        Text("Born Friday, December 5, 1958 at 7:19 PM CST, on Mom's 24th birthday.")
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .opacity(0.85)
                            .multilineTextAlignment(.center)
                        Text("Exact anniversary: December 5, \(BirthdayCountdown.calendar.component(.year, from: birthday)) at 7:19 PM CST")
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .opacity(0.85)
                            .multilineTextAlignment(.center)
                        Text("Michael Givens / MikeGyver Studio")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .opacity(0.9)
                            .padding(.top, 4)
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                }
            }
        }
        .onAppear(perform: scheduleMidnightRefresh)
    }

    /// Recompute `today` at the next Chicago midnight, then re-arm.
    private func scheduleMidnightRefresh() {
        let cal = BirthdayCountdown.calendar
        guard let nextMidnight = cal.date(byAdding: .day, value: 1, to: today) else { return }
        let delay = nextMidnight.timeIntervalSinceNow
        guard delay > 0 else { return }
        Task {
            try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            today = BirthdayCountdown.startOfToday()
            scheduleMidnightRefresh()
        }
    }
}
