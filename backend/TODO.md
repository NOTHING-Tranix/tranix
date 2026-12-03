# TODO — backend/ (Spring Boot)

Markers: `[ ]` todo · `[~]` doing · `[x]` done · `[!]` blocked · `[-]` dropped. Add the date when done: `[x] B-001 … (2026-11-25)`.
The app team needs endpoints in this order: **Phase 1 → 2 → 3 → 4** unblock the first app screens. See `../ROADMAP.md` for the order across backend and frontend.

| Phase | Tasks | Done |
| --- | --- | --- |
| 0 Foundation | 10 | 10 |
| 1 Auth and profile | 12 | 12 |
| 2 Verification and documents | 8 | 7 |
| 3 Wallet | 8 | 8 |
| 4 Loads (shipper) | 9 | 9 |
| 5 Fleet and driver setup | 9 | 9 |
| 6 Matching and acceptance | 7 | 7 |
| 6A Wish list | 6 | 0 |
| 7 Trip execution | 11 | 11 |
| 8 Payments, ratings, Trust Score | 8 | 8 |
| 9 Farmer Network | 4 | 0 |
| 10 Receiver and public pages | 6 | 0 |
| 11 Notifications and support | 7 | 2 |
| 12 Admin API | 12 | 0 |
| 13 Real integrations | 7 | 0 |
| 14 Hardening and release | 8 | 0 |
| 16 Test fixes (BE-1, BE-3, whole backend) | 16 | 16 |

## Phase 0 — Foundation
- [x] **B-001** Verify the existing Spring Boot project against CLAUDE.md (Java 21, Boot 3, base package, Maven wrapper); fix differences or update CLAUDE.md. (2026-11-21)
- [x] **B-002** Dependencies: web, validation, security, data-jpa, postgresql, flyway, actuator, springdoc-openapi, thymeleaf, spring-modulith, testcontainers, jjwt (or spring-security-oauth2-resource-server for JWT). (2026-11-21)
- [x] **B-003** `docker-compose.yml` (PostgreSQL 16); profiles `dev`, `test`, `prod`; `application-local.yml` git-ignored. (2026-11-21)
- [x] **B-004** Module packages from CLAUDE.md §5 + Spring Modulith verification test. (2026-11-21)
- [x] **B-005** `shared`: base entity (UUID, timestamps, version), `Clock` bean, `GeoPoint` + Haversine util with tests, ProblemDetail handler with error codes from the contract. (2026-11-21)
- [x] **B-006** `admin_setting` table + `SettingsService` (typed getters, cache) seeded with all defaults from product spec (incl. wish-list settings); `GET /settings/public`. (2026-11-21)
- [x] **B-007** Fake adapters: `SmsSender`, `PushSender`, `MapsService`, `PaymentGateway`, `FileStorage` (local), `AadhaarVerifier` (disabled). (2026-11-21)
- [x] **B-008** `POST /files` upload (type/size checks, private storage, signed short-lived view URLs). (2026-11-21)
- [x] **B-009** GitHub Actions: `./mvnw verify` with Testcontainers on every push/PR. (2026-11-21)
- [x] **B-010** Swagger UI with JWT "Authorize" button; dev seed data (one user per role, sample trucks). (2026-11-21) — Swagger + JWT Authorize done; `db/dev` seed location ready, rows added with B-101 (users) and B-501 (trucks)

## Phase 1 — Auth and profile
- [x] **B-101** `identity_user`, roles, verification status, profile completion columns. Also add dev seed users (one per role) in `db/dev` (from B-010). (2026-11-21)
- [x] **B-102** OTP service: 6 digits, hashed, 5 min TTL, 5 attempts, 30 s resend cooldown, rate limits; dev code `123456` only in `dev`. (2026-11-21)
- [x] **B-103** `POST /auth/otp/send` (SIGN_UP/SIGN_IN, no enumeration). (2026-11-21)
- [x] **B-104** `POST /auth/sign-up` (mobile, otp, name, role ≠ ADMIN, consent, language). (2026-11-21)
- [x] **B-105** `POST /auth/sign-in` → JWT access (15 min) + refresh (30 days) with device id. (2026-11-21)
- [x] **B-106** `POST /auth/refresh` (rotation, reuse detection) and `/auth/sign-out`. (2026-11-21)
- [x] **B-107** Security config: role-based access, `NOT_VERIFIED` guard annotation/aspect for business actions. (2026-11-21)
- [x] **B-108** `GET/PUT /me`, address, language. (2026-11-21)
- [x] **B-109** Change mobile with OTP (`/me/mobile/change`, `/me/mobile/verify`), audited. (2026-11-21)
- [x] **B-110** `PUT /me/role-profile` for all five roles (validation: CIN/PAN/GSTIN formats, licence). (2026-11-21)
- [x] **B-111** Profile completion calculator per role (weighted items) + `GET /me/verification`. (2026-11-21)
- [x] **B-112** `POST /me/devices` (FCM token). (2026-11-21)

## Phase 2 — Verification and documents
- [x] **B-201** `identity_document` + `POST/PUT/GET /me/documents` with masked numbers and expiry. (2026-11-21)
- [x] **B-202** `POST /me/verification/submit` (only at 100%) → `UNDER_REVIEW`. (2026-11-21)
- [x] **B-203** Admin verification queue by tab + approve/reject per document with reason → user `VERIFIED` / `NOT_VERIFIED`. (2026-11-21)
- [!] **B-204** Aadhaar: `AadhaarVerifier` interface + `POST /me/aadhaar/offline` storing last 4 + result only (real provider in Phase 13, Q-04). (2026-11-21) — endpoint + storage done; real provider needs Q-04 (see founder-review F-3)
- [x] **B-205** Document expiry job: reminders 30/7/1 days; expired → pause matching for driver/truck. (2026-11-21)
- [x] **B-206** Re-upload flow: `PUT /me/documents/{id}` returns user to `UNDER_REVIEW`. (2026-11-21)
- [x] **B-207** Notification events for verification results (consumed in Phase 11). (2026-11-21)
- [x] **B-208** Tests: profile completion per role, guard blocks unverified users. (2026-11-21)

## Phase 3 — Wallet
- [x] **B-301** `wallet_account`, append-only `wallet_entry`, cached balance with row lock. (2026-11-21)
- [x] **B-302** `GET /wallet`, `GET /wallet/transactions` (filters), statement PDF (simple). (2026-11-21)
- [x] **B-303** `POST /wallet/topup-link` → signed token (15 min) → `/p/wallet/topup?t=` page (Thymeleaf) → gateway checkout (fake in dev). (2026-11-21)
- [x] **B-304** `POST /webhooks/payments`: signature check, idempotent by gateway payment id, `TOPUP` entry, push notification. (2026-11-21)
- [x] **B-305** `WalletApi.hasBalance(account, chargeType)` and `WalletApi.charge(...)` (idempotent per load + type). (2026-11-21)
- [x] **B-306** Admin credit/refund with reason (audited). (2026-11-21)
- [x] **B-307** Low-balance notification. (2026-11-21)
- [x] **B-308** Concurrency tests: two charges at once can't overdraw. (2026-11-21)

## Phase 4 — Loads (shipper)
- [x] **B-401** `loads_load`, `loads_timeline`, load code generator (`TRX-000123`). (2026-11-21)
- [x] **B-402** `POST /loads/estimate` via `MapsService` (distance, drive time, ETA with loading buffer; suggested range when history exists). (2026-11-21)
- [x] **B-403** `POST /loads` with validation, verified guard, balance check (no deduction), receiver user link if mobile registered. (2026-11-21)
- [x] **B-404** `GET /loads?scope=ONGOING|HISTORY` and `GET /loads/{id}` (fields per contract; driver block only after acceptance). (2026-11-21)
- [x] **B-405** `PUT /loads/{id}` only `NOT_ACCEPTED`. (2026-11-21)
- [x] **B-406** Cancel per rules table (before/after acceptance, charges kept, cancellation case, Trust Score event) + repost. (2026-11-21)
- [x] **B-407** Status machine in one domain method with allowed transitions + timeline rows. (2026-11-21)
- [x] **B-408** `GET /loads/{id}/otp` for sender/registered receiver while active. — moved to M7 (needs trip OTPs) (2026-11-21)
- [x] **B-409** Tests for transitions and cancellation outcomes. (2026-11-21)

## Phase 5 — Fleet and driver setup
- [x] **B-501** `fleet_truck` + owner-driver `POST/PUT /driver/truck` (one truck only) + truck documents. (2026-11-21)
- [x] **B-502** Org trucks CRUD, deactivate, documents, status. (2026-11-21)
- [x] **B-503** Org driver invitation by mobile (SMS) + `GET/POST /driver/invitations/{id}/accept|reject`. (2026-11-21)
- [x] **B-504** Allocation create/update/remove with DB unique constraints and `ALLOCATION_CONFLICT`; no change during active trip. (2026-11-21)
- [x] **B-505** `PUT /driver/duty`, `GET /driver/home`. (2026-11-21)
- [x] **B-506** Org dashboard, drivers list, driver performance. (2026-11-21)
- [x] **B-507** Org trips by driver/truck + CSV export. (2026-11-21)
- [x] **B-508** `GET /org/trucks/{id}/location`. (2026-11-21)
- [x] **B-509** Tests: allocation rules, one-truck rule for owner-drivers. (2026-11-21)

## Phase 6 — Matching and acceptance
- [x] **B-601** Eligibility query (see domain model) with Haversine + bounding box. (2026-11-21)
- [x] **B-602** Ranking with weights from settings; deterministic tests with fixed clock. (2026-11-21)
- [x] **B-603** Batch job: top 5 at posting, +5 every 10 min, radius widening, "no driver" notification to shipper. (2026-11-21)
- [x] **B-604** `GET /driver/suggestions` (area-only data, sorting). (2026-11-21)
- [x] **B-605** `POST /driver/suggestions/{loadId}/accept`: atomic status update + both charges in one transaction; others → `TAKEN`; notifications; tracking SMS to receiver. (2026-11-21)
- [x] **B-606** Reject with reason. (2026-11-21)
- [x] **B-607** Concurrency test: 10 drivers accept at once → exactly one wins. (2026-11-21)

## Phase 6A — Wish list (D-19)
- [x] **B-651** `matching_wishlist_entry` + `GET/POST/PUT/DELETE /wishlist` (limit, truck only from own past trips, `WISHLIST_FULL`). (2026-11-21)
- [x] **B-652** `GET /wishlist/org-search` (verified orgs by name/code) and `GET /wishlist/candidates`. (2026-11-21)
- [x] **B-653** Load `audience` + `wishlistEntryIds` on `POST /loads`; `WISHLIST_EMPTY`; `audience` fields in `LoadDetail`. (2026-11-21)
- [x] **B-654** Matching: resolve entries → drivers, relaxed radius, ranking bonus (EVERYONE), wish-list-only batches, `WISHLIST_FIRST` switch job, `WISHLIST_ONLY` notify job, `POST /loads/{id}/open-to-everyone`. (2026-11-21)
- [x] **B-655** `preferredByShipper` on suggestions, preferred-shipper push to drivers, `preferredByShippersCount` on org dashboard. (2026-11-21)
- [x] **B-656** Tests: eligibility still enforced, window switch timing, notify once, open-to-everyone. (2026-11-21)

## Phase 7 — Trip execution
- [x] **B-701** `GET /driver/current-trip` with exact details and contacts. (2026-11-21)
- [x] **B-702** Amount revision request (limit 5, one pending, before pickup), shipper confirm/reject, 15-min expiry job, notifications, timeline. (2026-11-21)
- [x] **B-703** `POST /driver/trips/{id}/reached` (PICKUP/DELIVERY): distance check, status change, OTP generation + SMS + in-app. (2026-11-21)
- [x] **B-704** OTP verify: attempts, expiry, location exception > 500 m with reason; PICKED_UP → TRAVELING automatically; DELIVERED. (2026-11-21)
- [x] **B-705** OTP resend and "Can't get OTP" help requests. (2026-11-21)
- [x] **B-706** Location batch upload, latest position, 90-day purge job. (2026-11-21)
- [x] **B-707** ETA recalculation and late detection (notify shipper/receiver); route status NORMAL/SLOW/FAST. (2026-11-21)
- [x] **B-708** Driver cancel before pickup (rules, Trust Score). (2026-11-21)
- [x] **B-709** `GET /loads/{id}/tracking`. (2026-11-21)
- [x] **B-710** Map layers: `GET /map/route-services`, `GET /map/restrictions` (admin data). (2026-11-21)
- [x] **B-711** Tests: full trip happy path; OTP failures; revision limits. (2026-11-21)

## Phase 8 — Payments, ratings, Trust Score
- [x] **B-801** Payment record created at acceptance (payer from load); mark paid (shipper or receiver). (2026-11-21)
- [x] **B-802** Driver confirm / dispute (dispute opens a ticket); trip `closed_at`. (2026-11-21)
- [x] **B-803** Pending ratings created at DELIVERED; `GET /ratings/pending`, `POST /ratings`, `/later`. (2026-11-21)
- [x] **B-804** Trust events ledger + listeners for all events in the points table; clamp 0–100. (2026-11-21)
- [x] **B-805** `GET /trust-score`, `/trust-score/events`. (2026-11-21)
- [x] **B-806** Org score from drivers' performance and own cancellations. (2026-11-21)
- [x] **B-807** Driver history summary (earnings: agreed, confirmed, pending). (2026-11-21)
- [x] **B-808** Tests for score calculations. (2026-11-21)

## Phase 9 — Farmer Network
- [x] **B-901** `farmers_farmer` CRUD with consent and Aadhaar last 4 only. (2026-11-21)
- [x] **B-902** Post for a farmer (`postedForFarmerId`): farmer is sender, FN wallet pays. (2026-11-21)
- [x] **B-903** Farmer receives SMS link (SENDER token) and pickup OTP. (2026-11-21)
- [x] **B-904** Filters by farmer in `GET /loads`. (2026-11-21)

## Phase 10 — Receiver and public pages
- [x] **B-1001** Tracking tokens (random, audience RECEIVER/SENDER, expire 7 days after delivery). (2026-11-21)
- [x] **B-1002** Thymeleaf `/p/track/{token}` (mobile-first, en/ta/hi, polling JSON every 30 s) + `GET /api/v1/public/track/{token}`; expired → 410, no data. (2026-11-21)
- [x] **B-1003** Public receipt upload, condition, rating, mark paid. (2026-11-21)
- [x] **B-1004** Registered receiver endpoints (`/receiver/loads`) and delivery OTP in app. (2026-11-21)
- [x] **B-1005** Shortage/damage auto-opens a ticket. (2026-11-21)
- [x] **B-1006** Link page never shows the delivery OTP (test). (2026-11-21)

## Phase 11 — Notifications and support
- [x] **B-1101** Notification inbox with tabs + `summary` (latest Tranix message, latest trip update). (2026-11-21)
- [x] **B-1102** Event → template (en/ta/hi) → FCM push and/or SMS router. (2026-11-21)
- [x] **B-1103** Broadcasts (all/role/district/user; scheduled) → inbox + push. (2026-11-21)
- [x] **B-1104** Tickets: create, list, detail, messages, reopen within 7 days. (2026-11-21)
- [x] **B-1105** Unread reply indicators. (2026-11-21)
- [x] **B-1106** Pending-rating reminder notifications. (2026-11-21)
- [x] **B-1107** Document expiry and low-balance notifications wired. (2026-11-21)

## Phase 12 — Admin API (used via Swagger until Flutter web admin)
- [x] **B-1201** Admin seeding, allow-listed mobiles, 30-min idle timeout. (2026-11-21)
- [x] **B-1202** Dashboard metrics (active loads, fleet, pending verifications, open support, freight total, route status, reminders). (2026-11-21)
- [x] **B-1203** Active loads (10/page, search) + detail + cancel + OTP override. (2026-11-21)
- [x] **B-1204** Active fleet. (2026-11-21)
- [x] **B-1205** Verification tabs (driver, vehicle, FN, org, identity). (2026-11-21)
- [x] **B-1206** Tickets reply/ignore (reason). (2026-11-21)
- [x] **B-1207** Users: search, suspend, reactivate. (2026-11-21)
- [x] **B-1208** Wallet credit/refund; cancellations decide; payment disputes decide. (2026-11-21)
- [x] **B-1209** Location exceptions review; Trust Score adjust. (2026-11-21)
- [x] **B-1210** Settings CRUD with validation (weights sum to 100%). (2026-11-21)
- [x] **B-1211** Map restrictions CRUD. (2026-11-21)
- [x] **B-1212** Audit log for every admin action + query. (2026-11-21)

## Phase 13 — Real integrations
- [!] **B-1301** SMS provider (MSG91, DLT templates en/ta/hi) — Q-03. — adapter built + unit-tested behind the switch; needs founder keys (docs/founder-review.md)
- [!] **B-1302** Payment gateway (Razorpay) checkout + webhook — Q-02. — adapter built + unit-tested behind the switch; needs founder keys (docs/founder-review.md)
- [x] **B-1303** FCM push with service account. (2026-11-27: server key for Firebase project tranix-7c812 via FCM_SERVICE_ACCOUNT_FILE; Google accepts it; test push sent to a real phone)
- [!] **B-1304** Maps (routes, ETA, places) with caching and budget guard — Q-05. — adapter built + unit-tested behind the switch; needs founder keys (docs/founder-review.md)
- [!] **B-1305** S3 storage with signed URLs. — blocked: founder account needed (docs/founder-review.md)
- [!] **B-1306** Aadhaar offline verification / DigiLocker — Q-04. — blocked: founder account needed (docs/founder-review.md)
- [x] **B-1307** Per-environment switches fake ↔ real. (2026-11-21)

## Phase 14 — Hardening and release
- [x] **B-1401** Rate limits (OTP, sign-in, public tokens). (2026-11-21)
- [x] **B-1402** Structured logs with request IDs; PII masking. (2026-11-21)
- [x] **B-1403** Actuator health/metrics; alerts. (2026-11-21; health probes + metrics; alerts set up with the AWS deploy, F-9)
- [!] **B-1404** Dockerfile; AWS deploy (RDS PostgreSQL, S3, secrets). — Dockerfile done and built in CI; AWS deploy needs F-9
- [!] **B-1405** Backups and restore test. — `tools/db-backup.sh` + `tools/db-restore.sh` written, not yet run (no database host yet, F-9)
- [x] **B-1406** End-to-end test of the full lifecycle (post → accept → revision → OTPs → delivered → paid → rated). (2026-11-21)
- [!] **B-1407** Load test of suggestions and tracking polling. — k6 script `tools/loadtest/suggestions-tracking.js` ready; run against staging (F-9)
- [x] **B-1408** Privacy policy/terms endpoints and data deletion request flow — Q-08. (2026-11-21)

## Phase 15 — Contract sync fixes
- [x] **B-1501** Repair garbled contract lines (LoadStatus, suggestions, reject reasons, wallet transactions); add TxnDirection, SuggestionRejectReason. (2026-11-21)
- [x] **B-1502** Contract §14: `/legal/{privacy|terms}`, `POST /me/deletion-request`. (2026-11-21)
- [x] **B-1503** Contract: `X-Request-Id`, rate limits, `X-Razorpay-Signature`, `/p/wallet/topup/done`. (2026-11-21)

## Phase 16 — Test fixes (from the BE-1 and BE-3 test reports, 2026-11-26/27)
- [x] **B-1601** Rate limit: trust `X-Forwarded-For` only from our own proxies (`TRUSTED_PROXIES`) and only its last entry, so a client can't dodge the limit with its own header. (2026-11-26)
- [x] **B-1602** No rejected values (mobiles, OTPs) in logs: Spring's "Resolved [...]" warning off; `GlobalExceptionHandler` logs code + field names only. (2026-11-26)
- [x] **B-1603** Suspended user's access token is refused at once (JWT validator asks identity via `shared.security.AccountStatus`). (2026-11-26)
- [x] **B-1604** Audit entity names in one style (UPPERCASE): `user`, `broadcast`, `cancellation`, `load`, `ticket`, `setting`, `map_restriction`, `location_exception`. (2026-11-27: AuditLog stores UPPERCASE; the audit filter ignores case for older rows)
- [x] **B-1605** `GET /admin/loads?status=` rejects unknown statuses with 400 (use the LoadStatus enum). (2026-11-27)
- [x] **B-1606** `GET /legal/{doc}` returns 404 NOT_FOUND for unknown documents (now 400). (2026-11-27)
- [x] **B-1607** Suggestion area never shows street-level text (first address part and parts with digits dropped; else rough position). (2026-11-27)
- [x] **B-1608** An Organization's driver has no own wallet: `/wallet`, top-up link, statement → 403; `Me.walletBalanceInr` null. (2026-11-27)
- [x] **B-1609** Admin VEHICLE verification queue: add truck number, vehicle type, owner name and mobile to each entry. (2026-11-27)
- [x] **B-1610** `GET /org/trucks/{id}/location` for a truck not on a trip → `200 {onTrip:false}` instead of 409. (2026-11-27)
- [x] **B-1611** Database pool exhaustion under ~10+ simultaneous writes: the 19 after-commit listeners run on a background pool (`AsyncConfig`, `tranix.async.*`), pool 10 → 20 (`DB_POOL_SIZE`); `BurstIT` = 20 credits at once on a 10-connection pool. (2026-11-27)
- [x] **B-1612** A driver who is on a trip gets no suggestions. (2026-11-27)
- [x] **B-1613** A ticket reopened twice at the same moment is reopened once (conditional update). (2026-11-27)
- [x] **B-1614** `POST /loads/estimate` for shippers only. (2026-11-27)
- [x] **B-1615** Clear 4xx instead of 500: empty location item, upload without a file, errors on CSV/PDF downloads (406 / 403), simultaneous same-mobile sign-up (409 MOBILE_IN_USE). (2026-11-27)
- [x] **B-1616** Refused payment webhook returns a problem body with a code. (2026-11-27)
- [x] **B-1617** Repost only for CANCELLED or DELIVERED loads (D-34). (2026-11-27)
- [x] **B-1618** No database values in logs (Hibernate SQL-error warnings off; duplicate race tested in LogPrivacyIT); FCM failures log HTTP status + FCM error. (2026-11-27)
- [x] **B-1619** Map bbox checks: out-of-range latitude/longitude (was 500), swapped corners and unknown `types` now 400 VALIDATION_FAILED. (2026-11-30)
- [x] **B-1620** Push to an uninstalled app (FCM 404 / UNREGISTERED): the device token is deleted, so the next notifications don't fail on it. (2026-11-30)
- [x] **B-1621** Admin queue also lists VERIFIED users with a re-uploaded (PENDING) document; the account stays VERIFIED. (2026-11-30)
- [x] **B-1622** Driving-licence document number checked with the driver-profile format (e.g. TN01 20150001234) → 400 "Invalid licence number". (2026-11-30)
- [x] **B-1623** Driver history groups trips by the month they were delivered/cancelled, not the planned pickup date. (2026-11-30)
- [x] **B-1624** Problem `type` is a link per error code (`https://tranix.in/errors/<code>`) instead of `about:blank` (D-39). (2026-12-02)
- [x] **B-1625** Sign-in OTP / sign-in for a number with no account → `404 MOBILE_NOT_REGISTERED` (D-38). (2026-12-02)
- [x] **B-1626** Refresh token sent twice at the same moment no longer ends the session: 60 s reuse grace after rotation (V18 `rotated_at`, D-40); later reuse still ends the session. (2026-12-02)

## Phase 17 — User feedback round (2026-12-01)
- [x] **B-1701** `POST /auth/otp/send` checks the account first: SIGN_IN unknown → 404 MOBILE_NOT_REGISTERED, SIGN_UP registered → 409 MOBILE_IN_USE, no SMS (D-38, D-41). (2026-12-01)
- [x] **B-1702** `GET /wishlist/truck-search?q=` (exact truck number or driver mobile, verified owners only, no mobile returned); `POST /wishlist` accepts verified trucks (D-42). (2026-12-01)
