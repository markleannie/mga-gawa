# PortfolioPH security and sync setup

The repaired app uses Laravel as the authority for online accounts and SQLite for private offline content. Native app builds are deliberately deferred until requested. Existing user databases and the original prototype APK have not been replaced.

## Toolchain

The source requires Dart 3.10.7 or later. This workspace has a separate compatible SDK at `/home/hatkayke/tools/flutter-3.38.10` (Flutter 3.38.10, Dart 3.10.9). The original `/home/hatkayke/tools/flutter` installation was retained. Select the compatible SDK in your IDE. Java 17 is available at `/home/hatkayke/tools/jdk-17.0.20.1+1`.

Android configuration uses AGP 8.11.1, Gradle 8.13 with its published SHA-256 checksum, Kotlin 2.2.20, and Java 17. This matches the [AGP requirements](https://developer.android.com/build/releases/agp-8-11-0-release-notes) and [Kotlin compatibility table](https://kotlinlang.org/docs/gradle-configure-project.html). The existing APK declares `com.example.portfolioph`, minimum API 24 and target API 36; the application ID and SDK support were retained.

## Server configuration

Deploy Laravel with PHP 8.2+ and Argon2id support, required Composer extensions, a real database, HTTPS, a private `APP_KEY`, `APP_ENV=production`, `APP_DEBUG=false`, and an operational mail transport. Use the updated `composer.lock`; the dependency resolver is constrained to PHP 8.2 compatibility. Tests here ran on PHP 8.3.35.

Back up the actual deployment database before applying forward migrations. No production database was migrated during this repair. Deploy source and dependencies together, clear old route/config caches, apply forward migrations, and regenerate caches after validating environment settings. Avoid migration rollback as a data-recovery procedure: sync identities and history must be retained.

`php artisan admin:create EMAIL --name="Administrator"` prompts privately for a new password and creates only a new account. It never promotes or changes an existing user. Use `--role=teacher` or `--role=coordinator` for explicitly authorized staff provisioning. Normal registration always produces a student/user account.

API auth routes are under `/api/v1/auth`; private endpoints accept Sanctum bearer tokens. Admin web sessions use their separate web guard and CSRF protection. Password changes revoke tokens and invalidate admin sessions. Suspension prevents previously issued tokens from accessing the API.

Password recovery uses the normal Laravel password broker and a recovery-token email. Tokens expire after 60 minutes and can be used once. All valid recovery requests enqueue the same database-backed mail job; account lookup and delivery happen in the worker to avoid account-dependent response timing. Run `php artisan queue:work database --queue=mail` (or install the supplied mail-worker supervisor configuration). Without a running mail worker and working outbound mail, recovery delivery remains unavailable. Test mail delivery on a staging account before deployment; no real email was sent by the repair tests.

## Flutter configuration and identity

`API_BASE_URL` is the bare server origin, without `/api/v1`. Use `config/development.example.json` as a starting point for an emulator (`10.0.2.2` reaches the development host), or a reachable LAN address for a physical device. Production configuration must use the real HTTPS origin; `api.example.invalid` in the sample is a placeholder. Release mode rejects HTTP and does not enable demo registration. TLS verification is never disabled.

API tokens and session metadata use platform-backed secure storage. SharedPreferences holds non-sensitive installation preferences only. Linked offline credentials have a 30-day lease following successful server verification. Remote suspension/revocation is enforced when connected; an offline device cannot learn about a server change immediately. Logout clears active credentials and account-specific provider/navigation state.

Local SQLite IDs and server IDs are separate. `account_links` binds an authenticated server identity and origin to a local account. Legacy accounts are never merged because their emails match. The login screen offers **Link an existing local account**: prove the local password and the server password. If the server identity does not yet exist, explicitly select **Create a new server account** after proving the local password. Existing records retain their local IDs.

An account is bound to one server origin. Changing origins requires an explicit migration procedure; silently reusing another server's IDs, receipts or checkpoint is forbidden. Choose the final server origin before linking production accounts.

Legacy local SHA-256 credentials are upgraded to salted PBKDF2-HMAC-SHA256 (600,000 iterations) only after successful password verification. After migration is complete, use `ALLOW_LEGACY_PASSWORD_MIGRATION=false` to reject the old format. Existing server bcrypt hashes are similarly upgraded to Argon2id after verified login. Local-only forgotten passwords cannot be recovered by email alone; authenticated local changes require the current password.

## Offline queue and conflict handling

Portfolio/project mutations and their outbox snapshots commit together through SQLite triggers. The triggers use ordinary SQLite tables and do not require JSON1. Resume, academic content and profile edits enqueue account-document changes. Queue entries include operation ID, local owner, entity/local ID, action, creation time, attempt count, status, retry time and a frozen request.

Supported sync data includes portfolios, project text/links, template/visibility/review metadata, profile fields, education, experience, certifications, skills, contacts, reflections, achievements and essays. Resume rows have stable sync keys; reflection/project relationships are mapped by project client identity. Existing device-local certificate/image paths are retained. Media bytes are not uploaded or copied between devices; generic backend-only image/video/text PortfolioItem types are not exposed as projects.

The API accepts individual operations at `POST /api/v1/sync`. Operation receipts prevent duplicate writes after a lost response. Update/delete/restore requests require the last known server revision. The client retains a complete frozen request when retrying. Transient failures receive bounded exponential backoff; validation/authorization failures are not retried indefinitely. The UI displays pending counts and offers explicit retry and conflict choices.

**Use server version** discards the pending edits for that entity and applies its saved server snapshot. **Keep my changes** rebases explicitly against the fetched revision. Keeping an edit after a server deletion first restores the record, then reapplies the preserved local snapshot. A local deletion against a newer remote edit also requires an explicit conflict choice. Parent portfolios must exist before project operations can proceed.

`GET /api/v1/sync?cursor=INTEGER&limit=50` returns immutable, owner-scoped event snapshots in increasing event-ID order, including deletions and restores. Per-account database locks serialize writers and cursor reads. The client updates its checkpoint only in the same transaction that applies or retains every returned event. If application fails, the page and checkpoint roll back together.

Events, receipts and tombstones are retained indefinitely in this implementation. Do not purge them independently. A future retention policy must define checkpoint expiration and full-resync recovery first. Resume documents currently allow 200 entries per supported collection and a 1 MB payload; larger documents remain local and produce a terminal validation error rather than data loss.

Staff dashboards request authorized server summaries instead of reading other users' local databases. Ordinary accounts cannot access these summaries. Active job listings come from the backend with a per-account offline cache. Applying requires a connection and records a real application; repeat submission to the same job is idempotent. Native sharing and browser PDF downloads have actual implementations; platform UI still needs device validation after a build is authorized.

## Development/demo workflow

Local demo registration is available only in non-release builds with `ENABLE_LOCAL_DEMO=true`; enter your own test credentials in the registration form. No privileged accounts are seeded by Flutter, and no first-user promotion exists. Existing legacy local staff roles do not confer server staff permissions.

Laravel demo seeding requires all of: `APP_ENV=local`, `PORTFOLIOPH_DEMO=true`, a separate database whose name includes `demo`, and supplied `PORTFOLIOPH_DEMO_EMAIL`/`PORTFOLIOPH_DEMO_PASSWORD`. Never enable this against a production database. Administrator creation remains the explicit provisioning command.

The Jira helper now reads `JIRA_EMAIL` and `JIRA_API_TOKEN` from the environment. Rotate the credential previously embedded in that file through Jira. Removing it from source does not revoke it or erase historical copies. Do not commit environment files or signing keys.

## Checks and deferred release work

From the Flutter directory, use the compatible SDK for `flutter analyze` and `flutter test`. The HTTP end-to-end test normally skips unless `PORTFOLIOPH_E2E_URL` points at a disposable Laravel test server; run the full suite with that variable to exercise real HTTP synchronization. Never point that test at production: it creates test accounts and records.

Laravel's PHPUnit configuration uses an isolated in-memory SQLite database and separate cache paths. `php artisan test` also passed against a disposable MySQL 8.4 instance. Check `php artisan route:list`, migration status on the intended test/staging database, `composer audit --locked`, and `npm audit --package-lock-only`. These are checks, not app builds.

Release signing comes from ignored `android/key.properties` and an externally provisioned keystore; the example file contains placeholders only. Debug signing is not used for release. Without signing credentials, no distributable release is validated. Confirm the package identity against any existing store listing before considering a rename, and choose a version code higher than the last distributed release.

APK, App Bundle, frontend asset and physical-device builds/validation are deferred per the user's instruction. Configure staging HTTPS/mail and signing, then request the build and device-verification phase. The preserved prototype APK predates these fixes and is not evidence of the repaired app's behavior.
