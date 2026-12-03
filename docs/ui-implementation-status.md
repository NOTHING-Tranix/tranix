# Tranix UI/UX implementation status

Report: "UI debugging report.pdf" (36 pages). Plan and approved answers: `ui-implementation-plan.md`. Date: 2026-12-02. Frontend only; no backend or contract change.

**Checks:** `flutter analyze` clean. `flutter test`: 109 of 109 pass, including layout (no overflow) for every tab of every role at 360 px and 1024 px in English, and the existing phone checks in Tamil and Hindi at 1.3× text.

**Not verified:** nothing was looked at on a device, emulator or browser. Spacing, colour, visual hierarchy and how closely screens match the mockups are unverified. The widths test covers tab screens only, not detail pages, forms or dialogs. Tamil and Hindi wording was written by Claude and needs a native reader. The app was not run against the real backend.

Status: **Done** · **Partial** · **Skipped** (reason given).

## Shared (p8–9, p15, p20, p28)

| Item | Status | Note |
| --- | --- | --- |
| One status system, transport / negotiation / payment separate | Done | |
| Standard wording table | Done | |
| Farmer Network wording | Done | "Amount request" shows as "Rate Negotiation Pending", not p9's "Payment Pending" |
| DEBUG ribbon | Done | |
| Headings, cards, buttons, icons | Done | Not visually verified |
| Empty states with reason and action | Partial | Redesigned screens only; farmers, support and wallet unchanged |
| Loading skeletons or spinners | Done | Skeletons on the main lists, spinners elsewhere |
| Error messages with a fix | Partial | Existing localised messages kept; not rewritten |
| Whole card clickable | Done | |
| Only the selected nav item highlighted | Done | Already so |
| Consistent date and time | Partial | One formatter; history shows the year, live screens do not |

## Load Provider and Farmer Network (p1–9)

| Item | Status | Note |
| --- | --- | --- |
| Remove "From Tranix" card | Done | Messages stay in Notifications |
| My Loads tabs: Ongoing Trips, Active Loads, Recent Activity | Done | A delivered load with payment still open stays under Ongoing Trips |
| Load card layout, smaller wallet card, "Post a New Load" | Done | |
| Purpose banner | Done | Shorter, still dismissible |
| Post a Load: sections, order, grouping, quantity + unit, required marks, validation | Done | |
| Post a Load: progress indicator, fixed bottom button, success message | Partial | The fixed button is "Continue"; posting stays on the review step |
| Tracking: tabs, status, route, driver, ETA, Track Load, map, call | Done | Driver and ETA come from one extra detail request per ongoing load |
| History: All / Completed / Cancelled, search, amount, status, View Load Details | Done | |
| History: date filter | Partial | Filters loaded pages only, with a note |
| History: Rejected tab | Skipped | No such load status |
| History: Download Receipt | Skipped | No endpoint |
| Wish list: tabs, search, filters, details, Note / Remove, count, empty state | Done | |
| Wish list: verification status, detail pages | Skipped | Not returned by the API |
| Farmer Network Wish list in navigation | Done | Replaces the Profile tab; Profile opens from the avatar |

## Profile (p6–7, p14–15, p17–20)

| Item | Status | Note |
| --- | --- | --- |
| Header, completion explained, groups, descriptions, Sign out with confirmation | Done | All roles |
| Trust score "n/100" with explanation | Done | Lists only the events in product spec §12; document verification is not one |
| Identity and licence verification status | Done | Licence status only when a licence document exists |
| "Vehicle verification" status | Skipped | Not tracked; each truck document shows its own status |
| Notification preferences | Skipped | No setting exists; the item opens Notifications |

## Driver (p9–17)

| Item | Status | Note |
| --- | --- | --- |
| Home: invitation (company, date, Accept / Decline), duty texts, suggestions, vehicle, wallet, expiring documents | Done | |
| Home: latest trip update with View | Done | |
| Home: today's earnings | Skipped | No endpoint |
| Suggestions: filter names, banners, route, goods / quantity / weight, payment, distance, estimate, buttons, empty text | Done | |
| Suggestions: "View trip details" | Skipped | A suggestion has no more data than its card |
| Suggestions: shipper details, compatibility, instructions, return load | Skipped | No data; optional in the report |
| Current trip: six-stage tracker | Done | |
| Current trip: stage buttons | Partial | No "Start delivery" (the server has no such step); "Start navigation" is a separate button; summary appears after delivery is confirmed |
| Current trip: fields, addresses, calls, road help, fare revision, cancel | Done | |
| Current trip: emergency, report a problem, document upload | Skipped | Optional in the report; Support stays available after pickup |
| History: month / year, renamed totals, route, date, statuses, confirm, dispute | Done | `PAID` reads "Marked paid, please confirm"; "Payment Received" only when confirmed |
| History: search, payment and trip filters, trip details | Done | Within the selected month; first page only, as before |
| History: date range, receipt download, transactions | Skipped | Month picker only; no receipt endpoint |
| My Truck: field names, save button, document cards, why-needed text, preview, replace, expiry warning, upload progress | Done | |
| My Truck: vehicle photo, registration state, ownership type, "Last uploaded", delete document | Skipped | No fields or endpoints |
| Document status meanings | Done | |

## Organisation (p21–28)

| Item | Status | Note |
| --- | --- | --- |
| Dashboard: overview, summary, wallet history, alerts, recent activity, purpose text | Partial | Recent Activity is built from notifications |
| Dashboard: completed-trip total, maintenance count, payment requests | Skipped | Not in the API |
| Drivers: cards, masked mobile, filters, invited listed apart, details, assign, trip history, button and text | Done | |
| Drivers: licence number, view documents, edit, deactivate | Skipped | Not in the API |
| Trucks: richer cards, filters, Register Truck and text | Partial | No "Under Maintenance" |
| Truck details: vehicle, driver, RC, insurance, permit, trip history | Done | |
| Truck details: fitness, PUC, maintenance history | Skipped | Not in the API |
| Trips: View Trips By, status filter, cards with assignment and progress | Partial | Status filter is All / Accepted / In Transit / Delivered / Cancelled; no expected delivery |
| Trip details | Partial | 8 of 10 sections; no timeline or trip documents; contact is the driver only |
| Separate trip and payment status | Done | No Refunded or Partially Paid in the API |

## Receiver (p29–36)

| Item | Status | Note |
| --- | --- | --- |
| Description, search, status tabs, whole-card tap, nav labels, unread badge | Done | |
| Card layout | Partial | No freight amount on cards (only the paying receiver sees it, in details) |
| New / Rejected statuses; Accept, Reject, offers, Assign, View Reason | Skipped | Receivers never see unaccepted loads and have no such actions |
| Sorting | Partial | Delivery date, newest pickup, nearest pickup. No "Recently Received" (no date) or "Highest Freight" (would reveal hidden amounts) |
| History tabs, search, date filter | Done | No Rejected tab |
| Load details: status, places, dates, created, goods, sender, payer, rate history | Done | "Special handling" is the description; created date is the first timeline entry |
| Assigned Driver section, Call Driver, actual delivery time | Done | |
| Driver verification status | Skipped | Not returned to receivers |
| Confirm Delivery: heading, text, compact upload, condition cards, remarks, button, dialog | Done | |
| Shortage / damage fields | Partial | **Issue type and quantities are written into the remarks text in English**, not stored as fields |
| Success message | Partial | **Omits "The sender has been notified"**: the backend does not notify the sender |

## Behaviour changes to review

- Farmer Network has no Profile tab.
- The shipper home no longer shows a separate update card; updates are under Recent Activity.
- Organisation driver cards mask mobile numbers; the driver pop-up still shows the full number.
- Primary actions on Current Trip moved near the top.
- The mock mode has a new `loads_history.json`, so History shows finished loads.

## Open questions

1. Should the backend notify the sender when delivery is confirmed? The message can then say so.
2. Should shortage / damage details become real fields (contract, backend, admin view)?
3. Which of the skipped data should the backend add: licence number, maintenance, fitness and PUC, trip timeline for Organisations, receipt downloads, driver edit / deactivate?
4. Should history filters work across all pages? That needs status and date parameters on `GET /loads`.
5. Is replacing the Farmer Network Profile tab acceptable after seeing it on a phone?
6. `frontend/docs/screens.md` was updated only for the navigation bars. Should the screen descriptions be rewritten too?
