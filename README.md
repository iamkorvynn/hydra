# Hydra

A clean, local-only Material 3 water intake tracker and hydration reminder app built with Flutter.

## Features

- **Zero-account, local-only storage:** Backed by SQLite (`sqflite`) with no network calls, no ads, and no seeded demo data.
- **Dashboard:** Animated dual-wave progress ring showing ml consumed vs. daily goal, remaining ml, quick-add buttons (`100 / 200 / 250 / 330 / 500 ml`), custom intake entry, single-tap undo, daily pace indicator, current streak, 7-day average, and recent entries.
- **History & Streaks:** Current streak, longest streak ever, total days met, and a colour-coded month calendar with daily log inspection, editing, and deletion.
- **Patterns & Analytics:** 7-day and 30-day totals and daily averages, trend direction indicators, weekly intake vs. goal bar chart, 24-hour average intake chart, and top hydration days leaderboard.
- **Hydration Reminders:** Configurable recurring local notifications across waking hours (default every 2 hours from 8:00 AM to 10:00 PM), schedule preview, and optional inactivity nudge if you haven't logged water in X hours.
- **Settings & Backups:** Custom daily goal, body-weight recommendation (`35 ml/kg`), customizable quick-add presets, light/dark/system Material 3 theme, JSON/CSV export, JSON restore, and full data reset.

## Development

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```
