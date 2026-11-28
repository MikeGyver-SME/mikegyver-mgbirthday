# MG Birthday Countdown v1.0.0

An iOS app + WidgetKit extension for Mission MG Birthday, built the
same way as the MG Holiday Countdown: a big **"N DAYS UNTIL
MICHAEL'S BIRTHDAY"** count over Mike's Mission MG Birthday art,
with today's weekday + date underneath — the same layout as the
Holiday tile on his car display, CarPlay-safe.

Web poster: https://www.webhtml5.info/mission-mg-birthday/

## What it counts

- Michael's birthday, **December 5**, every year.
- Born **Friday, December 5, 1958 at 7:19 PM CST**, on Mom's 24th
  birthday — so **December 5, 2026 is the 68th birthday** (a
  Saturday), and December 5, 2027 is the 69th.
- Today, **Saturday, November 28, 2026**, the tile reads **7 DAYS
  UNTIL MICHAEL'S BIRTHDAY**. On December 5 itself it reads
  **HAPPY MICHAEL'S BIRTHDAY**. On December 6 it rolls to next
  year's birthday (364 days to Dec 5, 2027), so the tile never
  goes stale.
- The widget timeline is one entry per **midnight America/Chicago**,
  so the day and date flip at midnight Central on their own — no
  opening the app, no 24-hour timer drift.
- The app itself shows the same countdown plus the mission facts:
  "Turns 68 · Saturday, December 5, 2026", the born line, and the
  exact anniversary (December 5 at 7:19 PM CST).

Verified by simulation before shipping: Nov 28 -> 7 days, turns 68;
Dec 5, 2026 -> 0 (HAPPY, Saturday); Dec 6, 2026 -> 364 days to
Dec 5, 2027, turns 69; Jan 1, 2027 -> 338 days.

## The artwork (three decisions, all verified with mockups)

The source is Mike's `art.png` (1199x1312): MIKEGYVER STUDIO +
MISSION MG BIRTHDAY title across the top, an empty dark sky band,
then Earth, the cake, the rocket, the KJ5SES radio and the mic.

1. **Small (768x768, the CarPlay tile): blurred-fit.** The whole
   portrait fits over a blurred, darkened copy of itself, so the
   title and the cake are both fully in frame with only ~33px
   blurred side fill. The widget text is NOT in Holiday's top
   position: the top padding is **28pt instead of 8pt**, so the
   days line lands in the empty sky band below the title — exactly
   where the web poster draws its own countdown — instead of
   colliding with it. The credit is baked into the art at the top,
   so no overlay credit is added, and the bottom padding stays 8pt.
2. **Medium (1024x512, Home-Screen-only): full-bleed 2:1 crop.**
   A blurred-fit medium would be a narrow centre strip with wide
   blurred bars and the long "UNTIL MICHAEL'S BIRTHDAY" line
   spilling past the art. Instead the medium is a straight crop of
   the art's sky / Earth / cake band (y 250-850), no title, no side
   bars — so no top offset is needed and the "MikeGyver Studio"
   credit IS overlaid (the crop carries no baked credit).
3. **The app is not a full-screen overlay.** Holiday's art is a
   scene with no baked title, so big text over it works. This art
   already carries its title, and a full-screen scaledToFill would
   crop the M and the Y off it (phone screens are narrower than
   the art). So the app shows the square art whole, scaledToFit,
   with the countdown and the mission facts below it on the same
   dark navy as the web poster. There is no Portrait background
   asset — the app uses the Small square — by design, not by
   omission.

Fonts are the Holiday v1.1.1 sizes (Small: days 14, until-name 10,
date 8; Medium: days 20, until-name 12, date 10), which already
prove "UNTIL MICHAEL'S BIRTHDAY" fits: it shrinks to about 9pt
effective instead of wrapping or clipping. Every line is
lineLimit(1) + minimumScaleFactor, and the photo lives in
`containerBackground` (the Oct 28 CarPlay lesson: a photo in the
content ZStack can drive the view taller than the tile and crop the
top and bottom lines).

## Widget sizes

Small and Medium on the Home Screen. **CarPlay shows Small only**
(iOS 26+, on a car display that supports widgets) — Medium never
appears in the car, by Apple's design.

## 1. What is in here

- `MGBirthdayCountdown/` — the app (SwiftUI: art whole on top,
  countdown + mission facts below).
- `MGBirthdayWidget/` — the WidgetKit extension. Note the `@main`
  WidgetBundle in `MGBirthdayWidget.swift`: without it the appex has
  no `__swift5_entry` and App Store Connect rejects the build (90896).
- `Shared/` — the countdown math (`BirthdayCountdown.swift`) and the
  two background artworks, shared by app and widget. Widget images
  are 768px / 1024px JPEGs (~204KB + ~115KB on disk, ~2MB decoded
  each), well under the ~30MB extension limit.
- `project.yml` — XcodeGen spec (same shape as MG Holiday Countdown).
  Bundle IDs: `studio.mikegyver.mgbirthday` (app) and
  `studio.mikegyver.mgbirthday.widget` (extension).
- `push-mgbirthday.ps1` — pushes to GitHub and tags v1.0.0.

## 2. TestFlight (same signed pipeline as MG Holiday Countdown)

The workflow `.github/workflows/testflight.yml` is manual
(`workflow_dispatch`): it builds with XcodeGen, signs with a
distribution certificate + both provisioning profiles via fastlane,
and uploads to TestFlight with `pilot`. No code signing happens on
this machine — everything runs on the GitHub macOS runner.

## 3. First-time setup (do once)

This is a NEW app record, not an update to MG Holiday Countdown —
the Holiday app keeps counting through its own 9-event cycle
(after your birthday it counts to Christmas). Do not reuse its
App IDs or its repo.

1. Apple Developer portal → Identifiers → create two App IDs:
   `studio.mikegyver.mgbirthday` and
   `studio.mikegyver.mgbirthday.widget` (WidgetKit extension type
   for the second). No App Group is needed — the widget computes its
   own dates and shares no data with the app.
2. App Store Connect → create the app record for
   `studio.mikegyver.mgbirthday` before the first signed workflow
   run, or the upload fails even with the portal App IDs in place.
   Name it "MG Birthday Countdown".
3. Before running the workflow, check the portal certificate list:
   Apple allows two Distribution certificates per team. If both slots
   are already taken, revoke only one, then re-run — keeping the other
   leaves its profiles untouched.
4. GitHub repo → Settings → Secrets and variables → Actions, add the
   same four secrets MG Holiday Countdown uses: `ASC_KEY_ID`,
   `ASC_ISSUER_ID`, `ASC_KEY_P8`, `TEAM_ID`.
5. Create the empty repo `MikeGyver-SME/mikegyver-mgbirthday`,
   save `push-mgbirthday.ps1` and `mgbirthday-countdown-v1.0.0.zip`
   in `E:\Downloads`, and run the script. It pushes and tags `v1.0.0`.
6. Actions tab → run the "MG Birthday Countdown - Signed TestFlight"
   workflow **by hand** (workflow_dispatch — pushing a tag does not
   start it). When it goes green, install from TestFlight, then answer
   the export-compliance questionnaire: no encryption beyond the
   standard iOS kind, so the answer that clears Missing Compliance is
   the "none of the algorithms" option.
7. Long-press the Home Screen → + → MG Birthday Countdown → pick
   Small or Medium. After an update, remove the widget and add it back
   before judging it — a fixed build can still show stale behavior
   until the widget is re-added.

## 4. Adding it to CarPlay (after TestFlight install)

Requirements, all three: iPhone on **iOS 26 or later**, a car display
that supports CarPlay widgets (not every CarPlay display does), and
the car parked — these settings are changed on the phone, not while
driving.

1. iPhone → **Settings → General → CarPlay → your car → Widgets**.
2. Turn on **Show Widgets** if it is off, tap **Add Widgets**, and
   pick **MG Birthday Countdown** (Small).
3. Reconnect CarPlay (unplug/replug, or toggle wireless off and on).
   The tile appears in the dashboard widget stack, to the left of the
   dashboard.
4. If **Widgets is missing** from the CarPlay settings for your car,
   that means the phone is not on iOS 26+ or that display does not
   support CarPlay widgets — it is not a problem with this build.
   The Home Screen small widget still works on iOS 17+.
5. Expect glance-only in the car: the tile shows the count and today's
   date, but tapping it will not open the app in CarPlay (only a
   CarPlay app can be launched from there). On the iPhone, tapping
   the widget does open the app.

## 5. Versioning

`MARKETING_VERSION` 1.0.0, `CURRENT_PROJECT_VERSION` 1 in
`project.yml`. For the next release, bump `CURRENT_PROJECT_VERSION`
before re-tagging — TestFlight rejects a duplicate version/build pair.
