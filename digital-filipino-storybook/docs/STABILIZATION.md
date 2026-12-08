# Stabilization and UI improvements — 2026-10-12

The later reliability, filtering, startup, artwork optimization, and release
preparation work is documented in [the improvement report](IMPROVEMENTS.md).
It includes the current validation results and explicitly deferred builds.

The existing Flutter providers, repositories, SQLite persistence, four main
navigation tabs, and green palette are retained.

## Phase 1 — Functional fixes

- Restored the visible reader page from saved progress and clamped positions
  after content changes.
- Used push navigation for story details and the reader, preserving the
  originating screen and refreshing progress when the user returns.
- Serialized progress writes, awaited saves before reader exit, and added
  silent lifecycle/disposal saves without double-counting reading time.
- Used persisted page totals for Continue Reading labels.
- Made story-card rail heights accommodate accessibility text scaling.
- Connected the search clear button, synchronized filter/controller state,
  and prevented stale asynchronous searches from replacing newer results.
- Corrected the known pagong and tapang vocabulary errors and flagged all
  educational content for human language review.

Modified areas: `lib/app/router.dart`, Home/Discover/Library screens,
story detail and reader screens, story/progress/discover providers,
`lib/features/stories/models/story.dart`, shared story cards and search,
the story manifest/packages, and regression tests.

Validation at the Phase 1 checkpoint: analysis passed and 109 tests passed.
Human language review and device narration testing remained pending.

## Phase 2 — UI improvements

- Prioritized Continue Reading, added one featured story, and reduced repeated
  stories on Home and Discover.
- Added the Lahat category filter and corrected Discover search spacing.
- Added tablet content-width limits and simplified story-card metadata.
- Added an Offline catalogue view for bundled stories, kept bookmarks, moved
  collection creation to Collections, and added a story-selection sheet.
- Fixed collection-dialog controller ownership and empty-name validation.
- Matched badge progress to its actual unlocking rule and improved labels.
- Made reader vocabulary chips open definitions and made settings scrollable.

Modified areas: Home, Discover, Library, Profile, and reader screens;
Home/Library providers; the achievement service; shared cards, chips, covers,
search, and the new `content_frame.dart`; the theme and associated tests.

Validation at the Phase 2 checkpoint: analysis passed and 126 tests passed.

## Phase 3 — Artwork and content

Ten original illustrations are bundled as
`assets/stories/story_001/cover.webp` through `story_010/cover.webp`.
Each story uses its own decorative illustration on its pages. These are ten
distinct illustrations, not fifty page-specific illustrations. See
[artwork provenance and prompts](ARTWORK.md) and
[the editorial review register](CONTENT_REVIEW.md).

The content loader and seeder carry cover paths into SQLite and validate page
ordering, vocabulary page references, quiz answer indices, and local asset
paths. The content version was advanced to deliver corrections and artwork to
existing installations while preserving reading history.

Modified areas: content loader/seeder, story JSON and PNG assets, the manifest,
artwork documentation, and content/asset tests.

Validation: nine content-validation tests and ten bundled-content rendering
tests passed, including decoding illustrations from the offline Flutter bundle.

## Typography and final automated QA

Baloo 2 is bundled for headings and controls; Andika is bundled for reading
text. Both families' license files are included and registered at startup.
See [font sources and licenses](../mobile/flutter_app/assets/fonts/README.md).

Final validation after the font changes:

- Dart formatting passed.
- Flutter analysis reported no issues.
- All 158 tests passed.
- Tests cover small screens, tablets, landscape, 200% text scaling, both
  themes, keyboard-open search, loading/empty/error states, reader restoration,
  navigation, save failures, content upgrades, and offline artwork decoding.
- The Linux debug build succeeded and was launched on the local desktop.
- Rendered Home, Discover, Library, Profile, and reader previews are available
  in `docs/previews/`, in light and dark variants.

Regenerate previews from `mobile/flutter_app` with:

```sh
flutter test test/ui_preview_test.dart --dart-define=WRITE_UI_PREVIEWS=true
```

## Remaining verification

- A Filipino-language educator must review all stories, vocabulary, quizzes,
  age ranges, and artwork against the approved narrative.
- Narration must be tested on an actual Android/iOS device. Only the Linux
  desktop target was connected; speech-engine tests use fakes.
- Android's compile SDK was aligned with the locked plugins at API 36. The
  interrupted APK build is not claimed as validated.
- This Ubuntu desktop required a process-local GTK schema compatibility
  workaround to launch. System settings were not modified; the temporary
  runtime workaround is not part of the application package.
- The residual backend directory is incomplete and predates this work.
  Backend integration has not been tested or reintroduced into the app.
