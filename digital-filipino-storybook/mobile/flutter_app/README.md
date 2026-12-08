# Kuwento — Flutter app

The offline-first reading app for the Digital Filipino Storybook Platform.
Everything a child reads, hears and answers ships inside the bundle, so the
app works with no connectivity at all.

The repository README covers the product, the architecture and how content is
authored. This file is the short version for working in this folder.

## Stack

- Flutter, Material 3
- `provider` for state, `go_router` for routing
- `drift` over SQLite for stories, progress, quizzes and achievements
- `SharedPreferences` for device-level reading and theme settings
- `flutter_tts` for read-aloud narration

## Commands

```bash
flutter pub get
dart run build_runner build   # regenerate drift code after a schema change
flutter analyze
flutter test
flutter run                  # launch on a connected device or emulator
```

## Screens

| Screen | Route | Notes |
| --- | --- | --- |
| Home | `/` | Greeting, continue reading, featured and popular stories |
| Discover | `/discover` | Search and category filters, `?category=` deep links |
| Library | `/library` | Bookmarks, collections, in-progress stories |
| Profile | `/profile` | Reading stats, achievements, theme and reader settings |
| Story detail | `/story/:storyId` | Page preview, vocabulary, quiz entry |
| Reader | `/reader/:storyId` | Swipeable pages, narration, text size and night mode |

## Tests

`flutter test` runs widget tests for the home screen, provider tests for every
feature, repository tests against a real in-memory SQLite database, and
content tests that fail if a story package drifts from the manifest.