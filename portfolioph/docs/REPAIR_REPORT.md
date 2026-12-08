# PortfolioPH pre-build repair report

Date: 14 October 2026 (Asia/Manila).

## 1. Executive Summary

The Flutter app and Laravel backend now share a real authentication and synchronization contract. Ownership is enforced on the server and in local repositories; password recovery requires a verified single-use token; local legacy hashes upgrade after successful verification; account switches reset private UI state; and offline edits persist in an atomic, account-scoped queue.

Existing records were preserved through forward migrations. Tests used disposable databases. No real recovery email was sent, no production account was provisioned, no site was deployed, and the original prototype APK was retained. APK/App Bundle and frontend asset builds are deferred following the user's instruction. An earlier interrupted build attempt is not treated as release validation.

Additional fixes include real job applications, server-authorized academic summaries, moderation audit records, approval invalidation after content changes, private asset/export directories, PDF downloads/sharing, portable SQLite snapshots, stale Laravel cache cleanup, and dependency security updates. Deployment instructions are in [SECURITY_SYNC_SETUP.md](SECURITY_SYNC_SETUP.md).

## 2. Issues Resolved

| Original finding and root cause | Main files modified | Implemented solution and regression tests | Verification and remaining limits |
|---|---|---|---|
| **1. API portfolio ownership:** global listing and unguarded identifiers allowed cross-account operations. | Backend `PortfolioPolicy`, `PortfolioController`, `ProjectController`, `SyncService`, API routes, `UpdatePortfolioRequest`. | Policies, owner-scoped queries, parent authorization, protected nested project operations, validated fields, separate admin moderation permission. Tests reject cross-account read/update/delete/restore, project reparenting, anonymous access and ownership/moderation mass assignment. | Passed on SQLite and MySQL. Admins get explicitly authorized review access, not blanket private CRUD access. |
| **2. Password management:** local reset trusted an email; SHA-256 was unsalted and fast. | Flutter `auth_service`, `auth_provider`, `password_hasher`, `user_repository`, shared security dialogs; backend auth controller, recovery job/notification, hashing configuration. | Current-password changes, emailed time-limited single-use recovery, uniform queued recovery requests, salted PBKDF2 for local credentials, Argon2id for server credentials, verified SHA-256/bcrypt upgrades. Tests cover bad/current passwords, unauthorized reset, expiry/reuse, generic responses and legacy rehashing. | Passed. Real email delivery requires SMTP and a running mail worker. Local-only forgotten accounts cannot reset by email. Legacy acceptance has an explicit retirement flag. |
| **3. Account switching:** old selected IDs, global providers and delayed requests survived logout. | Flutter `account_session`, scoped repositories, `repository_scope`, provider registry, main/router, `account_notifier`, auth provider and refresh listener. | A new provider/navigation subtree per identity generation; valid portfolio selection; SQL account boundaries; old-request generation checks; secure-session expiry and serialized authentication. Tests switch two accounts, reject foreign queries/mutations/selections, and log out or switch while requests are pending. | Passed. No database deletion is used as logout or recovery. |
| **4. Sanctum:** token creation lacked trait/schema and inactive-account enforcement. | Backend User model, token migration, API routing/middleware, Sanctum config, auth controller and rate limiters. | Working bearer tokens with expiration, logout/revocation, active-account checks, separate web guard, rate-limited authentication and session-version invalidation. Tests cover token creation/access/revocation, invalid login, registration roles, suspension and admin-session invalidation. | Passed on both engines. Native token storage uses secure storage; its real Android UI/plugin behavior still needs device verification. |
| **5. Unsafe demo authentication:** startup created privileged users and promoted the first user. | Flutter auth service/provider/constants, Laravel seeders, explicit provisioning command and demo config. | No startup seeding or first-user promotion; no default demo passwords; explicit debug-only local registration; isolated opt-in server demos; new administrator/staff creation through a private password prompt. | Passed role tests; command discovery verified. Existing deployed/demo credentials must be rotated rather than silently deleted. |
| **6. Integration/sync:** remote services were placeholders and delta reads had no reliable cursor or conflict protection. | Flutter API/remote/sync services, local schema/migrations, sync provider/status UI, account links; backend sync service/controller, event and receipt tables, revisions. | Real HTTP auth, secure token persistence, timeouts, persistent snapshots/outbox, frozen idempotent retries, bounded backoff, explicit revision conflicts, stable owner-scoped event cursors and durable tombstones. Real HTTP test covers restart, project/resume data, another client's edits, both conflict choices, deletion/restoration and a second account. | Passed through the actual Laravel test server. Media bytes remain device-local; resume bundles are bounded to 1 MB/200 entries per collection. Offline server revocation is learned on reconnect or lease expiry. |
| **7. Validation/moderation:** wrong slug route parameter and discarded reviewer metadata. | Backend update request, Portfolio model/migrations, moderation controller, activity model, sync service; Flutter portfolio editor/gallery. | Existing slug may remain unchanged; duplicate slugs rejected; reviewer/time/reason persist; only pending reviews may be approved/rejected; owners cannot set privileged status; edits invalidate approval; audit and sync events commit with moderation. | Passed slug, transitions, authorization, metadata and content-edit tests. |
| **8. SQLite migration integrity:** suppressed errors and competing database services obscured incomplete schema upgrades. | Canonical local database service, `SyncSchema`, service compatibility export, project repository. | Critical errors abort transactional upgrades; schema/relationship validation; single open future; image schema moved into migrations; additive sync versions; ordinary SQL snapshot tables replace JSON1; legacy queues remain readable. Tests upgrade versions 1, 2, 5, 6 and 7 and verify rollback/retry after injected failure. | Passed without changing record counts or ownership. The logged SQL error in the rollback test is intentional and caught by the test. Actual damaged historical databases are retained and require explicit repair rather than destructive recreation. |
| **9. Android release setup:** Gradle 9.7.1 was outside the chosen AGP/Kotlin pairing; releases used debug keys. | Wrapper properties/checksum, app Gradle configuration, manifests, signing example and ignores. | Gradle 8.13/AGP 8.11.1/Kotlin 2.2.20/Java 17; private signing config with required-field validation; no debug release signing; HTTPS in release; backups disabled; compatible SDK installed separately. Read-only APK inspection confirmed the existing ID and API 24/36 support. | Configuration checked against authoritative requirements. **Native builds, signing validation and device tests are deferred.** Real signing credentials and release version metadata are still required. |
| **10. Testing/maintainability:** only smoke/examples covered a large duplicated codebase. | Flutter security/migration/UI/PDF/HTTP tests; Laravel feature/policy tests; auth compatibility exports, user-provider adapter, reusable dashboard/resume widgets and non-sensitive storage/settings facades. | Meaningful test coverage, shared security dialogs, shared auth implementations, one canonical database service, provider lifecycle guards, populated empty/error states and clearer errors. Irrelevant unit assertion was replaced with policy behavior; health test points at the real health route. | Analyzer and application tests passed in the final recorded run. Large screens still benefit from further gradual extraction; they were not rewritten. |

## 3. Authentication and Security

Laravel is authoritative for linked identity, account activity and staff permissions. Registration ignores client role/owner assignments. Mobile API tokens cannot act as admin web sessions. Admin sessions carry an authentication version so password changes invalidate earlier sessions, and suspended users lose token access.

Local credentials use a unique random salt and 600,000-round PBKDF2-HMAC-SHA256. Server credentials use Laravel Argon2id with 64 MB memory and four passes by default. Test-only work factors are lower. Existing local SHA-256 and server bcrypt hashes are verified before upgrading; hashes are not converted without the original password.

Recovery requests enqueue the same mail job whether the account exists or not; recipient lookup happens in the worker. Recovery tokens expire after 60 minutes, are consumed once, and do not grant access to unlinked local accounts. Password changes require current credentials. Tokens, session metadata and linked offline leases use platform-backed secure storage; ordinary preferences reject credential/session keys.

Privileged bootstrap behavior and hardcoded demo passwords were removed. Staff summaries are read through authorized server endpoints, not other users' SQLite records. Asset cleanup is limited to managed account directories, while legacy files are retained. Spreadsheet exports neutralize formula cells; admin state changes validate allowed values; user-facing errors avoid stack traces.

A Jira credential embedded in `scripts/setup_jira_sprints.py` was removed and replaced with environment variables. **Rotate it through Jira and address historical copies**; source editing cannot revoke it. No Jira request was executed during this repair.

Composer and npm lockfiles were updated within their existing major-version constraints. Laravel moved from 12.55.1 to 12.70.0; Guzzle from 7.10.0 to 7.15.5; related affected dependencies were updated. The initial advisories included [Laravel email validation](https://github.com/advisories/GHSA-5vg9-5847-vvmq) and [Guzzle host validation](https://github.com/advisories/GHSA-v5mv-p594-2x33). Final registry audits report zero advisories for those updated lockfiles; that is not a claim that no undiscovered vulnerabilities exist.

## 4. Flutter and Laravel Integration

The app has configurable origins, validated HTTPS in release, authenticated requests, timeouts and safe error parsing. Authenticated server IDs map to stable local IDs through verified account linking. Matching emails alone do not link accounts. An explicit link flow proves the local password and either logs in to, or explicitly creates, the server identity.

SQLite writes and their outbox snapshots commit together. Separate snapshot tables preserve portfolio/project edits without requiring SQLite JSON extensions. Operation IDs serve as idempotency keys; requests freeze before sending, so retry after a lost acknowledgement cannot send a different payload under the same key. Failed/unauthorized operations do not retry forever.

Immutable server events use monotonic cursor IDs and per-account writer locks. The client applies a page and advances its checkpoint in one transaction. Remote versions are retained when pending local edits exist. Explicit conflict choices either accept the server snapshot or rebase local edits; keeping an edit after remote deletion restores the record before reapplying it.

Resume/academic snapshots use stable row sync keys, preserve local certificate paths, remap reflection links and protect profile credentials/roles. Server-side revisions are used instead of device timestamps. Background/resume/manual synchronization refreshes visible providers and reports pending/retry/conflict status.

Jobs are fetched from the backend and cached per account. Quick Apply creates a real, owner-scoped, idempotent application and reports connectivity failure accurately. Recovery, admin review and account linking have real code paths. PDF generation is tested; file sharing and browser downloading replace fake success messages, but native/browser platform UI awaits runtime validation.

## 5. Database Changes

Laravel forward migrations add: an early guarded job-listing preparation step for MySQL foreign keys; Sanctum tokens; sync revisions/client identities/reviewer identity; account documents; immutable sync events; idempotency receipts; portfolio metadata; an authentication-version column; and stable identities for pre-existing records.

Flutter advances through schema versions 6–8 with account links, outbox entries, mappings, checkpoints, suppression control, tombstones, portable mutation snapshots, resume sync keys and review metadata. Older queued JSON payloads remain readable. Existing local user IDs and records are preserved. Failed migration tests verified transaction rollback and a safe retry.

Production migrations were **not** run. Laravel migration status was checked against the disposable test server; MySQL schema creation also passed in an isolated database. Event/tombstone retention is currently indefinite; pruning needs an explicit checkpoint-expiry/full-resync policy.

## 6. Testing Results

The final command results are recorded below; no native app build is counted as verification.

| Check | Status | Result |
|---|---|---|
| Flutter dependency resolution | Passed | Compatible SDK resolves the updated lockfile. |
| `flutter analyze` | Passed | No issues found. |
| `flutter test` with disposable HTTP server | Passed | Final test count recorded in the verification evidence below. No HTTP test skipped in that run. |
| Laravel `php artisan test` — SQLite | Passed | Final count recorded below; separate in-memory database. |
| Laravel `php artisan test` — MySQL 8.4 | Passed | Same feature/policy suite on a disposable MySQL database. |
| `php artisan route:list` | Passed | Auth, sync, owned resources, staff, jobs/application and admin routes register. |
| `php artisan migrate:status` | Passed | Forward migrations ran on the disposable test server. |
| Composer platform requirements | Passed | Required extensions and PHP 8.3.35 satisfy the lockfile. |
| Composer security audit | Passed | Zero reported advisories/abandoned packages after update. |
| npm lockfile security audit | Passed | Zero reported vulnerabilities after update; lifecycle/build scripts were not run. |
| PHP formatting/lint and Jira helper syntax | Passed | Final formatting/syntax evidence recorded separately. |
| APK/App Bundle/frontend asset builds | Deferred | Explicit user instruction; signing and platform validation are not certified. |
| Real SMTP, staging HTTPS and native-device interaction | Not run | Require deployment configuration and the later build/device phase. |

Initial failing checks exposed stale Windows-era caches, activity timestamp mismatch, wrong test route/guard assumptions, hash-fixture casting, UI overflow and schema/client issues. These failures were repaired and the relevant checks rerun. The migration rollback test intentionally emits a caught SQL error; it verifies that original rows/version survive, not that an upgrade error is ignored.

## 7. Release Readiness

The source is ready for review and a subsequent authorized build/validation phase. It is **not certified for production distribution**.

Required external inputs are a real HTTPS API origin, deployment database backup/access, `APP_KEY`, production environment settings, SMTP plus the database mail worker, a release keystore and passwords, final version code, confirmation of any store package identity, and rotation of previously exposed or demo credentials. Signing secrets stay out of Git. The original APK was inspected, not rebuilt or replaced.

Android version compatibility is documented in the [AGP requirements](https://developer.android.com/build/releases/agp-8-11-0-release-notes) and [Kotlin table](https://kotlinlang.org/docs/gradle-configure-project.html). Once builds are requested, validate the signed APK and AAB, secure-storage/share/image permissions, offline/reconnect behavior on real devices, and staging email delivery. Frontend assets also need their later production build.

## 8. Remaining Issues

- **Deferred verification:** APK/AAB/frontend builds and physical-device/browser interaction, as requested. Static analysis and tests cannot certify signing or native plugin behavior.
- **External configuration:** production HTTPS/database/mail worker/SMTP/signing/version metadata. No production infrastructure or credentials were invented.
- **Credential rotation:** the removed Jira credential and any pre-existing default/demo account passwords require owner-side rotation. Existing users were not silently deleted or reset.
- **Media portability:** image/certificate bytes remain local and are preserved; server media upload/storage contracts and generic backend media items need a separate design if cross-device media transfer is required.
- **Offline revocation:** a disconnected client uses its verified lease; immediate remote revocation cannot be learned without connectivity.
- **Bounded resume synchronization:** 1 MB and 200 entries per collection. Larger collections need a per-row/chunked contract; local data is preserved on validation failure.
- **Existing prototype product areas:** social networking/mentorship, live notification delivery and hosted Terms/Privacy content were not specified sufficiently to implement a new service or legal content. Existing placeholders are not counted as completed production features.
- **Scale and further refactoring:** whole-document resume conflicts are intentional; load testing and further extraction of large screens remain future quality work. No whole-app rewrite was attempted.

## 9. Final Status

Security, authentication, owner isolation, backend integration, offline queues, conflict handling and data-preserving migrations have implementations and regression evidence. Both database engines and the actual HTTP sync flow were exercised. PDF generation and common authentication layouts are covered.

Release configuration is prepared; release builds and device validation remain deferred. Deployment configuration, credential rotation and the documented prototype/product limitations remain explicit. The application must not be described as fully production-ready until those checks and inputs are completed.
