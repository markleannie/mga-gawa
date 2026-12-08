# Digital Filipino Storybook

An offline-first Android storybook app that teaches Filipino children to read.
Stories are bundled with the app, so a child on a plane or on a weak signal can
still read, listen, take a quiz and earn badges.

## What it does

- **Home** — time-aware greeting, pick-up-where-you-left-off, featured stories,
  popular stories and finished stories.
- **Discover** — search across titles, descriptions and keywords, plus category
  filters. Deep links from a Home category chip land on a pre-filtered list.
- **Library** — continue reading, bookmarks, and collections the child creates
  and deletes themselves.
- **Reader** — swipe through pages with adjustable text size, night mode and
  read-aloud narration from the on-device text-to-speech engine.
- **Vocabulary and quiz** — each story ships with word cards and a quiz; the
  attempt is scored and stored locally.
- **Profile** — reading totals, average quiz score, progress, achievements and
  theme settings. There are no accounts and nothing leaves the device.

## How it is built

| Concern | Choice |
| --- | --- |
| Language and UI | Flutter, Material 3, Filipino-first copy |
| State | `provider` (`ChangeNotifier` per feature) |
| Routing | `go_router`, tabs in a `ShellRoute` with a shared navigation bar |
| Content | Bundled JSON packages, no network layer at all |
| Storage | `drift` over SQLite for stories and progress, `SharedPreferences` for device settings |
| Narration | `flutter_tts` against the platform speech engine |

Screens never talk to the database directly. Each feature has a provider that
depends on the `StoryRepository` interface, so the UI can be driven by a fake
repository in tests while the app uses `LocalStoryRepository`.

## Layout

```
mobile/flutter_app/
├── assets/stories/          # 10 story packages + manifest.json
├── lib/
│   ├── app/                 # MaterialApp, go_router config, tab shell
│   ├── core/
│   │   ├── achievements/    # rule engine over local activity
│   │   ├── content/         # bundled content loader and seeder
│   │   ├── database/        # drift database, schema, DAOs
│   │   ├── narration/       # text-to-speech wrapper
│   │   └── theme/           # Material 3 themes and reader settings
│   ├── features/            # home, discover, library, profile, stories
│   └── shared/widgets/      # story card, cover, chips, search bar
└── test/                    # widget, provider and database tests
```

### Content pipeline

1. `assets/stories/manifest.json` lists the languages, categories, achievement
   rules and story packages.
2. `ContentSeeder` copies each `story_XXX/story.json` into SQLite on first run
   and replaces stale rows when the bundled version changes, so reading progress
   survives a content update.
3. `LocalStoryRepository` reads everything else back out of SQLite.

`test/content_test.dart` and `test/asset_packaging_test.dart` fail if a story
package or an asset declaration drifts from the manifest, and
`test/schema_migration_test.dart` covers upgrading an existing database.

## Development

```bash
cd mobile/flutter_app
flutter pub get
dart run build_runner build   # regenerate drift code after schema changes
flutter analyze
flutter test
```

Adding a story means dropping a `story.json` package into
`assets/stories/`, listing it in the manifest, and adding its directory to the
`assets:` block in `pubspec.yaml`. The asset test will point out anything you
forget.

## Notes

This repository is a self-contained product slice: no server, no accounts and
no telemetry, so the whole reading loop can be verified from the device alone.