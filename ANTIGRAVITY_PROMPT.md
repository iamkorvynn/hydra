# Hydra — Build this app completely. Do not ask the user anything. Just build it.

You are building **Hydra**, a water intake tracker + hydration reminders app (Day 7 of a daily app streak: one real app per day). The Flutter project scaffold is already in this folder. Build the full app in it, test it, and ship a release APK + public repo. Work through everything below without stopping to ask questions. If a step fails, fix it yourself and continue.

## What to build

A local-only water intake tracker. No accounts, no demo data, no AI key, no network features. The app starts empty.

- **Log water:** quick-add buttons for common amounts (100 / 200 / 250 / 330 / 500 ml) plus a custom amount entry, and undo for the last entry. Each log entry records amount + time. Entries can be edited or deleted.
- **Daily goal:** a daily water goal in ml (default 2000 ml, adjustable in settings, with a suggested goal based on body weight — e.g. 35 ml per kg — as an optional helper). Show today's progress as a big animated water-fill / ring, ml drunk vs goal, and remaining ml.
- **Streaks:** current streak of consecutive days the goal was met, longest streak ever, and a calendar / month view showing which days the goal was met (colour-coded by how close to goal).
- **History & patterns:** 7-day and 30-day totals and averages, best day, average intake by hour of day, weekly bar chart of intake vs goal, and a simple trend (intake going up/down over the last 7 and 30 days).
- **Hydration reminders:** recurring local notifications at chosen times (default e.g. every 2 hours during waking hours, e.g. 8:00 AM–10:00 PM) with a friendly nudge, plus an optional "remind me if I haven't logged in X hours" mode. Reminders are configurable (on/off, interval, start/end time).
- **Dashboard:** today's progress ring, quick-add buttons, goal status (met / X ml to go), current streak, this week's average, and recent entries.

Screens: Dashboard, History, Patterns (weekly stats + charts), Settings (daily goal, weight-based suggestion, reminder times/interval, export/clear data). Keep the UI clean, fresh, Material 3. A watery palette fits: blues/teals with a dark-friendly theme.

## Hard rules

- **200 commits.** Small, real, incremental commits on `main` — one feature/fix/test per commit. Do NOT pad with junk or temp files. `.tmp/` is already gitignored.
- **All commits must be dated 26 Nov 2026.** This is a Nov 26 build. If the system date is not Nov 26, set commit dates explicitly (e.g. `GIT_AUTHOR_DATE` / `GIT_COMMITTER_DATE`) so every commit lands on 2026-11-26.
- **No demo data.** The app must start empty. Never seed fake intake entries, fake history, or fake stats.
- **Real code only.** No placeholders, no TODO screens, no "coming soon".

## Repo

- Git identity: `Numaan Bin Husain <numaanbinhusain@gmail.com>`, default branch `main`.
- Create a **public** GitHub repo `iamkorvynn/hydra` with the `gh` CLI (already logged in as `iamkorvynn`) and push `main` there. Use HTTPS, not SSH.
- If the repo already exists, use it — do not create a duplicate.

## Quality gates — all must pass before you finish

1. `flutter analyze` — no issues.
2. Full `flutter test` suite green — aim for 400+ tests covering services, utils, and screens.
3. Release APK built: `build/app/outputs/flutter-apk/app-release.apk` (~60 MB expected). Verify `android.permission.INTERNET` is present with `aapt2 dump badging` before finishing. (The permission is already added to `AndroidManifest.xml` — verify it, don't assume it.)
4. `git log --oneline | wc -l` shows 200 commits, all pushed to the public repo.

## Build environment (already set up in this scaffold — verify, don't redo blindly)

- `android/gradle.properties` already has heap 1.5G, `org.gradle.daemon=false`, and IPv4 stack preference. Keep them.
- Every Gradle/Flutter invocation needs `JAVA_TOOL_OPTIONS="-Djava.net.preferIPv4Stack=true"` (Java loopback hangs on this VM otherwise and the Gradle daemon fails with "first result from the daemon was empty").
- `flutter_local_notifications` is in the deps (for hydration reminders) — core library desugaring is already enabled in `android/app/build.gradle.kts` (`isCoreLibraryDesugaringEnabled = true` + `desugar_jdk_libs:2.1.5`); keep it or the release build fails.
- Release builds take ~10–22 min on this machine — wait, don't assume it's stuck; check CPU and build-dir growth.
- Run `flutter pub get` first. Deps already in `pubspec.yaml`: `sqflite`, `path`, `intl`, `flutter_local_notifications`, `timezone`.

## Bugs to avoid

- Do NOT use a `ListView` for a form — fields scrolled out of the cache extent skip validation on save. Use `SingleChildScrollView + Column` for add/edit forms.
- `scrollUntilVisible` in widget tests needs a `Scrollable` finder. Widget-handler FFI/IO chains only advance on `realAsync` waits interleaved with plain pumps. Timed pumps hang test shutdown — plain pumps only. A shown snackbar queues the next one.

## When done, report back (in this chat)

- Commit count, test count (passed/total), `flutter analyze` result, APK size + path, aapt2 INTERNET confirmation, repo URL + HEAD hash.
- Honest note: on-device runtime is unverified (no emulator here) — the user will test on his phone.
- Do NOT ask the user for anything else. Build it, test it, ship it.
