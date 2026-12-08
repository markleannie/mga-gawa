# Reliability and reading experience improvements — 2026-10-12

The existing providers, repositories, SQLite database, four main tabs, offline
content model, green palette, Baloo 2 headings, and Andika reading text remain.
App builds were deferred at the user's request. The interrupted Android build
is not reported as validated.

## Phase 1: Saving, completion, and statistics

Resolved:

- Quiz results appear only after the attempt is saved. Failed writes retain
  answers and permit retry. Repeated submission taps cannot duplicate an
  attempt, and a badge failure cannot resubmit an already saved attempt.
- Bookmark saves coalesce rapid taps and roll back failed optimistic changes.
  Screen refreshes preserve pending selections. Reader, detail, and Library
  mutation failures display actionable errors.
- Opening the last page saves position without marking the story completed.
  The child chooses **Tapos na** after reading. Final-page time continues to
  count; completion dates survive rereading. Reader save errors remain visible
  above the controls and do not cover the retry button.
- Progress and bookmark read/write operations use SQLite transactions.
  Concurrent saves retain cumulative reading time.
- Home uses the complete finished-story count while limiting its displayed
  finished rail to six. Continue Reading sorts by last reading activity.
  Recommendations exclude all started stories, including those outside the
  displayed rails.
- Startup renders loading and retry screens before local initialization
  finishes. Retrying uses the same database and does not clear reading history.
- Async provider loads discard stale responses and avoid disposal notifications.
  A reader that finishes loading in the background does not count background time.

Modified areas:

- `mobile/flutter_app/lib/main.dart` and `lib/app/app_startup.dart`
- `lib/features/stories/widgets/quiz_sheet.dart`
- Story detail and reader screens, story models, and repository contracts
- Progress, Home, Library, and Profile providers and their screens
- `lib/core/database/daos/progress_dao.dart`

Validation: regression coverage for failed/retried writes, explicit completion,
completion-date preservation, concurrent repository writes, startup recovery,
real Home totals, recency, and background loading passes in the final suite.

## Phase 2: UI and narration

Resolved:

- The existing GoRouter now retains each tab's navigator through an indexed
  stateful shell. Switching tabs preserves Home scroll position, Discover query,
  and Library selection. Home, Library, and Profile refresh their data when
  selected; detail and reader screens continue to use push navigation.
- Discover debounces typing by 250 ms, invalidates older requests immediately,
  caches category data, and builds filtered result cards lazily.
- Reading-level and maximum-duration filters compose with search/category
  filters. Clear-all resets every filter. Empty messages describe these choices.
- Filter sheets accommodate the keyboard and large text. Error results scroll.
- Reader settings include a persistent smaller-illustration option. Quiz result
  celebrations wrap instead of overflowing. Navigation height accommodates
  accessibility text scaling.
- Narration ignores stale speech completions and suppresses notifications after
  disposal. Configuration checks language support; Android selects an installed
  offline voice rather than relying on a network voice. Settings provide retry.
- User-facing reward terminology uses **badge** and read-aloud terminology uses
  **pagbasa nang malakas**. The four navigation labels remain Home, Discover,
  Library, and Profile.
- Badge cards and celebrations use bundled Material icons, avoiding missing
  emoji glyphs. Covers show a designed placeholder while decoding, and preview
  tests wait for the actual resized image providers before capturing screenshots.

Modified areas: app router/shell, Discover provider/screen, reader settings and
screen, quiz sheet, Profile screen, narration service, and shared badge/cover
widgets.

Validation: both themes at 200% text scaling cover small screens, landscape,
tablets, filter sheets, keyboard-open filters, final-page save errors, quiz
results, startup errors, and the full navigation shell. Narration protocol and
race tests use controlled engines/platform responses; audible device testing
remains pending. Updated screenshots are in [previews](previews/).

## Phase 3: Artwork and content review

The ten distinct illustrations are now lossless WebP. Every decoded RGBA pixel
was compared with the original PNG during conversion. Total artwork decreased
from **30,392,241 to 21,906,056 bytes**, a **27.9% reduction**. Original PNGs remain
in Git history at `39f96c7c`. Covers decode at a display-appropriate width.

Story JSON and the content manifest reference the new local paths. Content
version **5** delivers them to existing installations through the existing
seeder. Offline asset decoding and progress-preserving upgrade tests pass.

All ten educational packages remain **pending human language review**. No new
translations, facts, or educator approvals were invented. The complete
[educator worksheet](CONTENT_AUDIT.md) includes source narratives, vocabulary,
quiz answer keys, and current artwork. See [review instructions](CONTENT_REVIEW.md).

Approval requires a reviewer, calendar date, reference links, a completed
checklist, a digest of the reviewed source, and digests of its referenced assets.
Changed text, artwork, or narration invalidates the approval. The runtime loader
and release checks verify these records; they do not certify language accuracy.

Modified areas: story artwork/JSON, manifest, cover widget, content loader,
`tools/review_content.py`, its tests, and content documentation.

Remaining: an educator must correct and approve the narratives, vocabulary,
quizzes, levels, age ranges, and illustration consistency. Page-specific artwork
should follow the approved narrative; pages currently reuse each story's cover.

## Phase 4: QA and release preparation

Final checks completed locally:

- `dart format --output=none --set-exit-if-changed lib test integration_test`: passed.
- `flutter analyze --no-pub`: no issues.
- `flutter test --no-pub --dart-define=WRITE_UI_PREVIEWS=true`: **209 tests passed**.
- `python3 -m unittest discover -s tools/tests`: **8 checks passed**.
- Workflow YAML parsing and signing-file serialization with synthetic fixtures:
  passed. No real signing keys were generated or supplied.
- `git diff --check`: passed.
- `python3 tools/review_content.py --require-approved`: correctly rejects the
  ten pending packages and pending manifest.

Added `integration_test/app_flow_test.dart` for catalogue search/clear, pushed
navigation, resume, and explicit completion using bundled content and isolated
real SQLite. It has been analyzed but **not run on a native target** because
doing so would build the app.

Added GitHub workflows for formatting, analysis, Flutter/Python tests, debug APK
checks, and manually preparing a signed Android bundle. Hosted workflows have
not run in this session. The bundle workflow checks educator approval first and
does not publish to a store.

Android configuration uses AGP **8.10.1**, Gradle **8.11.1**, JDK **17**, and API
**36**. The distribution checksum comes from Gradle's official download service.
The selected tooling follows [Android's AGP compatibility table](https://developer.android.com/build/releases/agp-8-10-0-release-notes).
Release signing uses `android/key.properties`; a missing key stops release tasks
instead of falling back to debug signing. See the example file and
[Flutter's signing guide](https://docs.flutter.dev/deployment/android#sign-the-app).

Remaining verification:

- Native integration tests and iOS builds. The Android debug APK subsequently
  built successfully as recorded below.
- Audible Filipino narration on an actual device with its offline voice
  installed, including airplane mode, stop/resume, page changes, and backgrounding.
- TalkBack/VoiceOver, cold-start/memory profiling, and production release checks.
- Private upload signing credentials and hosted workflow execution.

The residual backend is incomplete and remains untracked. Backend integration
has not been implemented or validated.

## Local APK build with lower memory use

The Android debug APK built successfully with:

```sh
cd mobile/flutter_app
flutter build apk --debug --target-platform android-arm64 --no-pub
```

`android/gradle.properties` limits the Gradle Java heap to 1536 MiB and metaspace
to 512 MiB, uses one worker, disables parallel builds, enables caching, and runs
the Kotlin compiler in the Gradle process. These limits do not cap total build
memory: native allocations and other build processes use additional RAM.
`android/app/build.gradle` now selects NDK 27.0.12077973 to match the locked
Android plugins. Idle Gradle daemons were stopped before and after the build.

The generated `build/app/outputs/flutter-apk/app-debug.apk` is approximately
195.5 MiB after the KuwentoSprout branding rebuild. The packaged display name
and all five new launcher icon densities were verified. ZIP integrity and
Android signature verification passed. This is a
debug APK built for ARM64 testing; debug dependencies also package native
libraries for other architectures. It is not a production release artifact.
Actual installation, the native integration test, and audible device narration
remain unverified.
