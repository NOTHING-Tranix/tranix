# Tranix UI/UX implementation plan

Source: "UI debugging report.pdf" (36 pages, all read, mockups included). Page numbers below are PDF pages (p1–p36).
Status: **waiting for approval. No app code has been changed for this report.**

**Legend:** `[ ]` can be built with today's API · `[~]` can be built only in part · `[x]` already in the working tree · `[Q n]` depends on question n (section 8) · `[B]` blocked: needs a backend or contract change, so it is skipped unless you ask for it.
**Priority:** taken from the report where it states one; `*` marks a priority I assigned.

## 1. Stack

| Area | Used |
| --- | --- |
| Framework | Flutter 3.50 / Dart 3.14, Android first (web later) |
| UI | `material_ui` (Material 3), shared widgets in `lib/core/widgets` |
| Styling | `lib/core/theme/app_theme.dart` |
| Routing | `go_router`, one bottom-nav shell per role (`core/router`) |
| State | `flutter_riverpod` |
| Network / models | `dio`, `freezed`, `docs/api-contract.md`, mock fixtures in `assets/mock` |
| Languages | ARB files: English, Tamil, Hindi. Every new string needs all three |
| Checks | `flutter analyze`, `flutter test` (run in WSL on this machine) |

**Working tree:** branch `fe/feedback-fixes` holds an earlier, uncommitted round of Organisation, Receiver and theme changes (analyze clean, 94 tests passing). This plan builds on it.

## 2. Design tokens (already exist)

`app_theme.dart` has colours, status colours with soft backgrounds, a 4 px spacing scale (`Gap`), radius 14 for cards and 12 for controls, and type sizes. Shared widgets: `AppCard`, `CardHeader`, `InfoRow`, `SearchField`, `FilterTabs`, `StatTile`, `StatGrid`, `SectionTitle`, `EmptyState`, `ErrorState`, `LoadingSkeleton`, `StatusChip`, `PrimaryButton`, `showConfirmSheet`. No new token set is needed.

The report's mockups are partly dark. I will follow their layout and keep the app's light theme.

## 3. Report pages mapped to screens

| Report | Pages | Screen (file under `frontend/lib/features`) |
| --- | --- | --- |
| LP/FN Home | p1–2 | `ShipperHomeScreen` (`shipper/presentation/shipper_screens.dart`) |
| Post a Load | p2–4 | `PostLoadScreen`, `ReviewLoadScreen` (same file) |
| Tracking | p4–5 | `LoadListScreen(ongoing: true)` |
| Load History | p5–6 | `LoadListScreen(ongoing: false)`; Receiver: `ReceiverLoadsScreen(ongoing: false)` |
| Wish List | p6–8 | `WishlistScreen` (`shipper/wishlist_feature.dart`) |
| Profile (all roles) | p7–8, p14–15, p17–20 | `ProfileScreen` (`profile/presentation/profile_screens.dart`) |
| Farmer Network wording | p8–9 | ARB files, role-based labels |
| Driver Home | p9–10 | `DriverHomeScreen` (`driver/driver_feature.dart`) |
| Suggestions | p10–11 | `SuggestionsScreen` (`driver/suggestions_screen.dart`) |
| Current Trip | p12–13 | `CurrentTripScreen` (`driver/trip_feature.dart`) |
| Driver History | p13–14 | `DriverHistoryScreen` (`payments/payments_feature.dart`) |
| My Truck and documents | p16–17 | `TruckFormScreen`, `LockerScreen` |
| Organisation Dashboard, Drivers, Trucks, Trips | p21–28 | `organization/org_feature.dart` |
| Receiver Incoming Loads | p29–33 | `ReceiverLoadsScreen(ongoing: true)` |
| Receiver Load Details, Confirm Delivery | p33–36 | `ReceiverLoadScreen` (`receiver/receiver_feature.dart`) |

**Report items with no matching screen or feature:** Wish List in the Farmer Network navigation (screen exists, no tab: Q6); Organisation truck maintenance; driver documents seen by an Organisation; Receiver accept / reject / counteroffer; notification preferences.

**Screens with no report page** (they get shared styling and the status/wording rules only): splash, welcome, sign-up, sign-in, OTP, unsupported role, wallet, trust score, notifications, support and tickets, legal, verification, verification review, document form, change mobile, edit basics, role details, farmers list, location picker, shipper load detail.

## 4. What the code says about the business-rule questions

| Topic | Finding | Plan |
| --- | --- | --- |
| "Amount request" | It is a driver asking for a higher **freight amount** before pickup; the shipper confirms or rejects (D-05). Payment is a separate record | "Rate Negotiation Pending". p9 says "Payment Pending" for the same label, which would be wrong |
| Payment statuses | Only `PENDING`, `PAID` (payer says paid), `CONFIRMED` (driver confirms), `DISPUTED` | "Payment received" only for `CONFIRMED`. No Refunded, Partially Paid or Payment Requested (Q4) |
| Rejected loads | There is no rejected load status. A driver's "Not interested" only hides the suggestion | No "Rejected" tab, status or "View Reason" |
| Trust score | Real factors (product spec §12): on-time and late trips, cancellations, ratings, upheld complaints, payment confirmations and disputes, admin adjustments. Differs by role | Explain with these only. The report's sample text mentions document verification, which does **not** count |
| Verification sub-statuses | Overall account status, plus a status per document (including driving licence and each truck document). No single "vehicle verified" flag | Show identity and licence status and per-document truck statuses; no combined vehicle status |
| Preferred by shipper | `preferredByShipper` flag exists | Already shown only when true |
| DEBUG ribbon | Flutter draws it only in debug builds; release builds have none | Also turn it off in code so screenshots are clean |
| History showing Traveling | The server returns only closed or cancelled loads. The mock data returns the same list for both | Fix the mock; filter defensively |

## 5. Shared work (do first)

- [ ] High* — One status system: `StatusChip` for transport, negotiation, payment and document statuses, kept as separate chips. Add document "Expiring soon" and "Expired" (30 days, as the server counts)
- [ ] High* — Standard wording: In Transit, Picked Up, Delivered, Payment Pending, Load History, View Load Details, Track Load, Recent Updates (en, ta, hi) [Q1]
- [ ] High* — Role-based wording helper for Farmer Network terms [Q1]
- [ ] High* — One date and time format with the year where records are historical
- [ ] Medium* — Skeletons on list screens; empty states with a reason and a next action; error messages with a fix
- [ ] Medium* — Whole card clickable; consistent headings, padding, buttons, icon sizes
- [x] Only the selected bottom-nav item is highlighted
- [ ] Medium* — Turn off the DEBUG ribbon

## 6. Module checklists

### 6.1 Load Provider and Farmer Network

**High**
- [ ] Home: remove the "From Tranix" card (still in Notifications); compact purpose banner [Q2]
- [ ] Home: smaller wallet card; "Post a New Load" button [Q1]
- [ ] Home: "My Loads" tabs Ongoing Trips / Active Loads / Recent Activity [Q3]
- [~] Home and Tracking cards: status, pickup → drop, driver name, ETA, Track Load. Driver and ETA are not in the list response [Q5]
- [ ] Tracking: the three tabs; route/map and call-driver quick actions from load detail
- [ ] Post a Load: sections in the report's order; date, start and end time grouped; location cards with pin; quantity and unit side by side; weight and vehicle type stay in Goods Details; clearer payer and offer choices
- [ ] Post a Load: step indicator (Details → Review → Posted); button fixed at the bottom; keep the existing review step
- [x] Required markers, mobile and quantity validation, success message
- [~] History: tabs All / Completed / Cancelled; search by Load ID (server search); amount and final status; View Load Details [Q7]
- [B] History: "Rejected" tab (no such status); Download Receipt (no endpoint)

**Medium**
- [~] History: date filter [Q7]
- [ ] Post a Load: field styling and spacing
- [ ] Wish list: tabs Saved Trucks / Previous Trips / Find Transporters; search and filter; truck number, type, availability, transporter, trust score; visible Note and Remove buttons; saved count; empty state
- [~] Wish list: per-item verification status is not returned. Only verified owners can be added, so no badge is shown
- [B] Wish list: truck or Organisation detail pages
- [ ] Farmer Network: add Wish List to navigation [Q6]
- [ ] Profile: header, completion explained, grouped sections, description under each item, Sign Out separated with confirmation (applies to all roles)

### 6.2 Driver

**High**
- [ ] Current Trip: six-stage tracker mapped from the load status
- [ ] Current Trip: one primary button per stage [Q8]
- [ ] Current Trip: trip ID and status on top; amount, goods, quantity, weight and estimate as separate fields; address, contact and Call for both ends; large Navigate button
- [x] Petrol, weighbridge, puncture, toll and restrictions layers exist; present them more clearly
- [ ] "Request fare revision"; Cancel stays secondary (confirmation exists)
- [ ] Home*: invitation card with company, date, Accept / Decline; duty toggle with the report's explanations; suggestion count with View; vehicle card; wallet with Top up and Transaction history; expiring documents with Renew / Upload
- [ ] Suggestions*: renamed filters; duty banner; clear route; goods, quantity and weight separately; amount, distance and time to pickup, estimate; "Accept trip"; "Not interested"; empty-state wording
- [ ] History*: month and year picker; "Total agreed amount", "Amount received", "Amount pending", "Confirm payment received"; route and date with year [Q4]
- [ ] Trust score "73/100" with an information button using the real factors

**Medium**
- [ ] Home: latest trip update with trip, time and View trip
- [ ] History: search by trip ID, payment and trip status filters (within the selected month); open trip details from data already loaded
- [~] My Truck: new field labels, "Save vehicle details", edit
- [~] My Truck documents: one card each with status, valid-until, expiry warning, preview, replace when rejected or expired, upload progress, "Why are truck documents needed?"
- [~] Documents: merge "Documents" and "Document locker" only if they show the same files [Q9]
- [B] Vehicle photo, registration state, Owned / Leased; "Last uploaded" date; delete a document; notification preferences; today's earnings; payment receipt download
- Skipped (the report lists these as optional extras): emergency help, trip document upload, return-load details, loading instructions

### 6.3 Organisation

**High**
- [~] Dashboard: Organisation Overview (name, verification, totals); Operational Summary (active trips, available trucks and drivers, pending actions); wallet with transaction history
- [~] Dashboard alerts: expiring truck documents, drivers pending verification, unallocated drivers
- [~] Dashboard: "Recent Activity" built from notifications; purpose text from p22
- [~] Trips: "View Trips By" All / Driver / Truck; separate status filter [Q10]; trip cards with driver, truck, progress by status
- [~] Trip details: sections 1–6, 8 and 10 of the ten
- [~] Drivers: name, **masked** mobile, truck, availability, verification; filters including Pending Verification; invited drivers listed separately
- [ ] Drivers: View Driver Details, Assign Truck, View Trip History; "+ Add / Invite Driver" with supporting text
- [~] Trucks: richer cards; filters All, Available, On Trip, Documents Expiring, Documents Pending
- [~] Truck details: vehicle, driver, RC, insurance, permit, trip history
- [ ] Trucks: "+ Register Truck" with supporting text
- [B] Licence number; view a driver's documents; edit or deactivate a driver
- [B] Maintenance status, filter and history; fitness certificate and PUC (document types are only RC, insurance, national permit)
- [B] Trip expected delivery, timeline and trip documents
- [B] "Payment requests awaiting approval" (no such workflow)
- [B] Dashboard completed-trip total (not in the dashboard response; I will not count it on the phone)

**Medium**
- [x] Search on drivers, trucks and trips
- Already enforced by the server: restricting actions to the Organisation account

### 6.4 Receiver

**High**
- [ ] Confirm Delivery: heading and explanation; compact photo upload (1–5); condition options as two described cards; "Additional remarks (optional)" with placeholder; "Confirm Delivery" button; confirmation dialog
- [~] Shortage/damage fields: issue type and quantities [Q11]
- [ ] Success message [Q12]
- [~] Incoming cards: status, goods, quantity, pickup, drop, expected delivery, freight amount [Q13], whole card clickable
- [~] Status filters and wording: All / Before pickup / Rate Negotiation / In Transit / Arrived [Q14]
- [ ] Description under the heading [Q14]; search "Search by Load ID, commodity or location"
- [~] Sorting: Pickup Date, Delivery Date, Highest Freight Amount, Nearest Pickup Date
- [ ] Load History (shared p5 rules): All / Completed / Cancelled, search, date filter
- [B] New and Rejected statuses; Accept, Reject, View Offer, Send Counteroffer, Assign, View Reason. Receivers never see unaccepted loads and have no such actions
- [B] "Recently Received" sort (no received date)

**Medium**
- [ ] Bottom nav "Incoming Loads" and "Load History"; unread badge on Notifications
- [ ] Load details: locations and dates, creation date (first timeline entry), amount and who pays, sender, description, rate changes if returned
- [ ] "Assigned Driver" section, vehicle registration number, "Call Driver" button; actual delivery time from the timeline
- [B] Driver verification status (not returned to receivers)

## 7. Order of work and checks

1. Shared status, wording, formats and states.
2. High items: Driver Current Trip → Receiver Confirm Delivery → LP/FN Home, Post a Load, Tracking, History → Organisation → remaining Driver pages.
3. Medium items, module by module.
4. `flutter analyze`, `flutter test`, new tests for filters, trip stages and delivery confirmation; layout tests at phone and tablet widths in all three languages.
5. `docs/ui-implementation-status.md`: every item marked done, partial or skipped, with reasons.

I can check layout through widget tests. I cannot promise a visual check on a real device; anything not seen on screen will be marked as unverified.

## 8. Questions (a recommended answer is given for each)

1. **Wording conflicts.** p1 says "Post a New Load", p9 says use "Post a Load" in both modules, p8 says Farmer Network uses "Post a Transport Request". *Recommended:* Load Provider "Post a New Load" on the home button and "Post a Load" elsewhere; Farmer Network uses the p8–9 terms ("Post a Transport Request", "Create Request for a Farmer", "My Active Requests", "Tranix Announcements").
2. **Banners.** *Recommended:* remove the "From Tranix" card on every home; replace the large welcome card with a shorter, dismissible purpose banner like the p1 mockup.
3. **Tab meanings.** *Recommended:* Ongoing Trips = a driver is assigned and the trip is not finished; Active Loads = still waiting for a driver; Recent Activity = trip notifications.
4. **Driver payment wording.** `PAID` means the payer says they paid, but the driver has not confirmed. The report offers "Payment processing". *Recommended:* "Marked paid, please confirm"; "Payment received" only after confirmation.
5. **Driver name and ETA on list cards.** *Recommended:* fetch the existing load detail for ongoing trips only (a few extra requests, no contract change). Alternative: add both to the list response (backend change).
6. **Farmer Network Wish List.** The bar already has five tabs. *Recommended:* replace the Profile tab with Wish List; Profile stays on the avatar button at the top.
7. **History filters.** The list is paged and the API has no status or date filter. *Recommended:* filter the loaded items and keep "Load more", with a note that more may exist. Complete filtering needs a backend change.
8. **Trip buttons.** The server moves a trip only through "reached" and OTP steps. "Start delivery" has no matching action, and there is no summary after delivery. *Recommended:* Start navigation (opens maps) with Reached pickup → Confirm loading completed (enter pickup OTP) → Reached destination → Confirm delivery completed (enter delivery OTP) → View trip summary (opens Driver History).
9. **Documents vs Document locker.** The locker shows personal and truck documents; "Documents" opens verification. *Recommended:* keep both, renamed "Personal documents" and "Saved documents" with descriptions.
10. **Organisation status filter.** There is no separate "Assigned" status, and unaccepted loads do not belong to an Organisation. *Recommended:* All / Accepted (before pickup) / In Transit / Delivered / Cancelled.
11. **Shortage or damage details.** The API accepts only a condition, a 500-character remarks text and up to 5 photos. Choose: (a) change the contract and backend to store issue type and quantities; (b) show the fields and write them into the remarks text, with no backend change; (c) description and photos only. *Recommended:* (b) as a stopgap, (a) if you need to report on quantities.
12. **Success message.** The report says "The sender has been notified." **The backend does not notify the sender**; a shortage or damage report only opens a support ticket. *Recommended:* "Delivery confirmation submitted successfully." until the backend sends that notification.
13. **Freight amount for receivers.** The server sends it, but receivers see payment details only when they pay the freight. *Recommended:* show the amount only when the receiver pays (known on the details page, not in the list, so leave it off list cards).
14. **Receiver description and filters.** The p29 text mentions "load requests, offers", which receivers do not have. *Recommended:* "View loads coming to you, track ongoing deliveries and confirm receipt."

Reply with "go, use the recommendations", or list the numbers you want to answer differently.
