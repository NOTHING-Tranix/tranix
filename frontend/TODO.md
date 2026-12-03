# TODO — frontend/ (Flutter, Android first)

Markers: `[ ]` todo · `[~]` doing · `[x]` done · `[!]` blocked · `[-]` dropped. Add the date when done.
"Needs" = backend task that must exist (or use `USE_MOCK=true` fixtures until it does). Order across both sides: `../ROADMAP.md`.

| Phase | Tasks | Done |
| --- | --- | --- |
| 0 Foundation | 12 | 12 |
| 1 Auth and onboarding | 6 | 6 |
| 2 Profile and verification | 7 | 7 |
| 3 Wallet, notifications, support | 7 | 3 |
| 4 Load Provider | 10 | 6 |
| 5 Driver | 12 | 10 |
| 6 Ratings and Trust Score | 3 | 0 |
| 7 Farmer Network | 4 | 0 |
| 8 Organization | 5 | 0 |
| 9 Receiver | 3 | 0 |
| 10 Release | 8 | 0 |
| 11 Later: Flutter web + Admin | 3 | 0 |

## Phase 0 — Foundation
- [x] **A-001** Verify the existing Flutter project (Dart 3, Android minSdk 23+, package name `in.tranix.app` or chosen id); update CLAUDE.md if different. (2026-11-21) — app id `in.tranix.app` (+ `.dev` for the dev flavor), minSdk ≥ 23
- [x] **A-002** Add packages from CLAUDE.md §4; analysis_options with flutter_lints. (2026-11-21)
- [x] **A-003** Folder structure from CLAUDE.md §5 with empty feature folders. (2026-11-21)
- [x] **A-004** Env config via `--dart-define` (API_BASE_URL, USE_MOCK, ENV); flavors dev/prod. (2026-11-21) — Gradle flavors dev (default via pubspec `default-flavor`) / prod; dev allows http to 10.0.2.2
- [x] **A-005** Theme (Material 3 tokens from ui-guidelines) + shared widgets skeletons. (2026-11-21)
- [x] **A-006** Localisation: ARB en/ta/hi, `flutter gen-l10n`, language provider. (2026-11-21)
- [x] **A-007** Dio provider + interceptors (language, auth, refresh single-flight, error → AppException, mock). (2026-11-21)
- [x] **A-008** `shared/models`: all enums + DTOs from `api-contract.md` (freezed/json) with unknown-enum fallback; unit tests for parsing. (2026-11-21)
- [x] **A-009** Error code → localised message map; `ErrorState`, `OfflineBanner` (connectivity_plus). (2026-11-21)
- [x] **A-010** go_router with role shells and redirects; route constants. (2026-11-21) — tabs are placeholders; LP/FN home lists ongoing loads (mock)
- [x] **A-011** Mock fixtures in `assets/mock/` for auth, me, wallet, loads, suggestions. (2026-11-21)
- [x] **A-012** CI: GitHub Actions running `flutter analyze` and `flutter test`. (2026-11-21)

## Phase 1 — Auth and onboarding (needs B-102…B-106)
- [x] **A-101** Splash (S-01) with refresh + `GET /me` routing. (2026-11-21)
- [x] **A-102** Welcome + language (S-02). (2026-11-21)
- [x] **A-103** Sign up pages + OTP input with SMS autofill (S-03). (2026-11-21)
- [x] **A-104** Sign in + OTP (S-04); lockout message. (2026-11-21)
- [x] **A-105** Secure token storage, deviceId, sign-out. (2026-11-21)
- [x] **A-106** Widget tests for sign-up/sign-in validation. (2026-11-21)

## Phase 2 — Profile and verification (needs B-108…B-111, B-201…B-206)
- [x] **A-201** Profile screen (S-05) with completion ring and common fields. (2026-11-21)
- [x] **A-202** File/photo pick, compress, upload (`POST /files`) with progress. (2026-11-21)
- [x] **A-203** Documents (ID proof options; Aadhaar option hidden until enabled by settings) + role-profile sections. (2026-11-21)
- [x] **A-204** Submit for verification; verification status screen (S-06). (2026-11-21)
- [x] **A-205** Profile pop-up sheet (S-07). (2026-11-21)
- [x] **A-206** "Complete verification" blocking sheet reused across features. (2026-11-21)
- [x] **A-207** Change mobile with OTP. (2026-11-21)

## Phase 3 — Wallet, notifications, support (needs B-301…B-304, B-1101…B-1104)
- [x] **A-301** Wallet screen (S-08) + transactions with filters. (2026-11-21)
- [x] **A-302** Top-up via external browser link; refresh on resume. (2026-11-21)
- [x] **A-303** FCM setup, token registration, foreground notifications, tap routing. (2026-11-27: Firebase project tranix-7c812; push confirmed on a real phone)
- [x] **A-304** Notifications screen with tabs (S-09) + home cards. (2026-11-21)
- [x] **A-305** Support new ticket, list, thread, reopen (S-10). (2026-11-21)
- [x] **A-306** Home cards: latest Tranix message and trip update. (2026-11-21)
- [x] **A-307** Low-balance and verification banners on homes. (2026-11-21)

## Phase 4 — Load Provider (needs B-401…B-409, B-702, B-801)
- [x] **A-401** LP home (LP-01). (2026-11-21)
- [x] **A-402** Post a load form with map pin picker and estimate (LP-02). (2026-11-21)
- [x] **A-403** Review + post; insufficient balance / not verified sheets keeping form data. (2026-11-21)
- [x] **A-404** Tracking list + load detail with timeline, live map polling, driver block, call (LP-03/04). (2026-11-21) — list, detail, timeline, driver block, call; live map polling lands with B-70x tracking in M7 (A-405 extension)
- [x] **A-405** Amount request card confirm/reject; pickup OTP card. (2026-11-21)
- [x] **A-406** Edit (not accepted), cancel with rule preview, repost. (2026-11-21, built in M4)
- [x] **A-407** History (LP-05) and payment mark-paid (LP-06). (2026-11-21)
- [x] **A-408** Wish list screen with "From my trips" and "Find organization" tabs, notes, remove, limit (LP-07) — needs B-651, B-652. (2026-11-21)
- [x] **A-409** "Offer to" section in post-a-load with entry selection; `WISHLIST_EMPTY` handling — needs B-653. (2026-11-21)
- [x] **A-410** Wish-list status banner and **Open to everyone** on load detail; "Add to wish list" from history — needs B-654. (2026-11-21)

## Phase 5 — Driver (needs B-501…B-505, B-601…B-711, B-802)
- [x] **A-501** Driver home with duty switch, invitation banner (DR-01). (2026-11-21)
- [x] **A-502** Driver profile: licence, selfie, own truck form, Org invitation accept/reject, Locker (DR-02). (2026-11-21)
- [x] **A-503** Suggestions list with sort, polling, accept (LOAD_TAKEN handling), reject reasons (DR-03). (2026-11-21)
- [x] **A-504** Location permission explainer + Android foreground service + background location. (2026-11-21)
- [x] **A-505** Offline location queue + batch upload. (2026-11-21)
- [x] **A-506** Current trip screen with status-driven step button (DR-04). (2026-11-21)
- [x] **A-507** Map with markers, Navigate intent, layer chips (route services, restrictions). (2026-11-21) — Navigate intent + layer chips with nearby list; on-map markers need the Maps key (F-5)
- [x] **A-508** Reached flow with outside-radius reason; OTP sheet with resend and help (DR-05). (2026-11-21)
- [x] **A-509** Amount revision request (x of 5, pending state) and cancel before pickup. (2026-11-21)
- [x] **A-510** History with earnings summary; payment confirm/dispute (DR-06). (2026-11-21)
- [x] **A-511** Widget tests: accept race, OTP sheet, step button per status. (2026-11-21)
- [x] **A-512** "Preferred by this shipper" tag on suggestions and preferred-load push routing — needs B-655. (2026-11-21)

## Phase 6 — Ratings and Trust Score (needs B-803…B-805)
- [x] **A-601** Rating pop-up on app open with Later once (S-11). (2026-11-21)
- [x] **A-602** Trust Score screen with events (S-12). (2026-11-21)
- [x] **A-603** Trust Score badges on cards (suggestions, driver block). (2026-11-21)

## Phase 7 — Farmer Network (needs B-110, B-901…B-904)
- [x] **A-701** FN registration form with per-type ID validation (FN-01). (2026-11-21)
- [x] **A-702** Farmers list/add/edit (FN-02). (2026-11-21)
- [x] **A-703** Post for a farmer (FN-03) + "Posted for" and farmer filter. (2026-11-21)
- [x] **A-704** FN bottom navigation and home. (2026-11-21)

## Phase 8 — Organization (needs B-502…B-508)
- [x] **A-801** Org dashboard (OR-01) incl. "Shippers who prefer you". (2026-11-21)
- [x] **A-802** Trucks list/detail/add/documents/track (OR-02). (2026-11-21)
- [x] **A-803** Drivers add/list/performance (OR-03). (2026-11-21)
- [x] **A-804** Allocation flows with conflict handling (OR-04). (2026-11-21)
- [x] **A-805** Trips by driver/truck + CSV export link (OR-05). (2026-11-21)

## Phase 9 — Receiver (needs B-1004)
- [x] **A-901** Receiver incoming loads (RC-01). (2026-11-21)
- [x] **A-902** Load detail with delivery OTP card, receipt upload, mark paid, rating (RC-02). (2026-11-21)
- [x] **A-903** Receiver navigation and notifications. (2026-11-21)

## Phase 10 — Release
- [x] **A-1001** App icon, splash, app name in 3 languages. (2026-11-21; localised app name, brand splash, placeholder adaptive icon — final logo F-10)
- [x] **A-1002** Permissions copy and privacy disclosures (location, camera, notifications) for Play Console. (2026-11-21; docs/play-console.md)
- [!] **A-1003** Crash reporting (Firebase Crashlytics) and basic analytics events. — needs the Firebase project (F-4)
- [!] **A-1004** Performance pass on low-end device (startup, map screens, list scrolling). — needs a run on a real low-end phone
- [x] **A-1005** Tamil/Hindi layout review; font scaling 1.3×. (2026-11-21; test/layout_i18n_test.dart: every tab, ta/hi, 1.3×, 360 dp)
- [!] **A-1006** Integration tests: shipper and driver happy paths against dev backend. — needs an emulator + a running dev backend (backend lifecycle is covered by LifecycleIT)
- [!] **A-1007** Signed release build (AAB), Play internal testing track. — release signing reads android/key.properties; prod AAB builds; needs the upload key + Play Console (F-10)
- [x] **A-1008** Confirm no in-app purchase code paths (D-13). (2026-11-21; test/release_checks_test.dart)

## Phase 11 — Later: Flutter web + Admin
- [ ] **A-1101** Make shared code web-safe; web build for shipper and Organization.
- [ ] **A-1102** Admin panel routes (`/admin/**`) using admin API.
- [ ] **A-1103** Web deployment.

## Phase 11 — Contract sync fixes
- [x] **A-1101** Privacy policy / Terms screens and "Delete account" in the profile menu (opens a deletion request ticket); legal pages readable signed out; profile menu scrolls on small screens. (2026-11-21)

## Phase 12 — Test fixes (2026-11-27)
- [ ] **A-1201** Profile menu: show the Wallet item only when `Me.walletBalanceInr` is not null (Receivers and Organization drivers have no wallet — B-1608).
- [x] **A-1202** Driver location while on duty (D-37): `DutyLocationService` sends `PUT /driver/duty` about every 1 km (≥ 2 min apart); starts on duty, stops off duty / on a trip / on sign-out; explainer text covers duty; confirm sheet scrolls for long messages. (2026-11-30)
- [x] **A-1203** Show the new error `MOBILE_NOT_REGISTERED` (sign-in with a number that has no account, D-38) as "This number is not registered. Sign up first." with a Sign up button; the auth interceptor can rely on refresh being safe to call twice (D-40).

## Phase 13 — User feedback round (2026-12-01)
- [x] **A-1301** Account check before the OTP: register-first / sign-in-instead card (D-38, D-41). (2026-12-01)
- [x] **A-1302** Verification page: editable steps, 100% per finished step, ID proof limited to PAN/Voter ID/DL, Review & submit page; Submit removed from Profile. (2026-12-01)
- [x] **A-1303** Document page: view → Edit → remove/add files (Google-Forms style), requirement card, 1–3 files, 10 MB. (2026-12-01)
- [x] **A-1304** Required fields marked `*` with a legend on every form. (2026-12-01)
- [x] **A-1305** Document/licence validity as MM/YYYY. (2026-12-01)
- [x] **A-1306** Receivers: no wallet entry or route (also closes A-1201 for receivers). (2026-12-01)
- [x] **A-1307** Live refresh (resume, tab switch, push, pull-to-refresh), double back to exit, back from Verification returns to the previous page. (2026-12-01)
- [x] **A-1308** Push: tab routes opened with go (blank page fix), closed-app taps, data-only messages; set up once per sign-in. (2026-12-01)
- [x] **A-1309** Wallet: one top-up link at a time, link reuse, single return-from-browser poll, refresh throttle. (2026-12-01)
- [x] **A-1310** Wish list "Add truck / driver" (worked with before + find by truck number/mobile, D-42); welcome banner per role; theme refresh. (2026-12-01)
