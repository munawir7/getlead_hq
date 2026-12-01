# Getlead HQ Mobile – Open Backend Questions

Questions for the backend developer. Fill in the **Answer** line as you get replies.
Base URL: `https://hq.getlead.co.uk/api`. All tests used a normal staff account's Bearer token.

Status: ⛔ blocks release · ⚠️ app works with a workaround · ❓ need information

---

## 1. Tasks

**1.1 ✅ Create task on the API route — fixed (1 Dec)**
`POST /api/tasks` with `{"title":"Test","description":null,"assigned_to":null,"priority":"normal","due_date":null,"category":"other","project_id":null}` returns `{"ok": false, "error": "Admin only"}`. The web route `POST /tasks` works for the same account.
Can staff create tasks on the API route, like the web route?
Answer: Fixed (1 Dec). Staff can create tasks; `POST /api/tasks` returns `{"ok": true, "count": 1}`.

**1.2 ✅ Priority update — fixed (1 Dec)**
`PUT /api/tasks/{id}` with `{"priority":"high"}` returns `200 {"ok": true}`, but `GET /api/tasks/{id}` still shows the old priority. `status` on the same endpoint saves correctly, and the web route saves priority correctly.
Is `priority` missing from the allowed/fillable fields on the API update?
Answer: Fixed (1 Dec). Priority is saved.

**1.3 ⚠️ Projects**
There is no projects list endpoint and no project field in the task JSON. The app uses fixed project ids for now.
Can we get `GET /api/projects` and a `project` / `project_id` field in the task JSON?
Answer (partly, 1 Dec): only an admin can set the project on a task, so the app hides the Project field in Create Task for staff. Still open: `GET /api/projects` and `project_id` in the task JSON.

**1.4 ✅ Dashboard counts — answered (30 Nov)**
`GET /api/dashboard/my` has no due-today or in-progress counts. The app counts them from the task list.
Can `tasks_due_today` and `tasks_in_progress` be added?
Answer: Not needed (backend, 30 Nov). The app counts them from the task list and now loads every page of `/api/tasks`, not only the first 20.

**1.5 ❓ Due date one day off on the web**
One task shows a due date of 9 Nov on the web, but the API returns 10 Nov. This looks like a timezone conversion on the web side. (Note for the web team.)
Answer:

**1.6 ⛔ Task history times are 5½ hours early**
After a status change (e.g. Normal → Done) the **comment** time is correct ("just now"), but the new **history** entry shows "5 hours ago". The app reads both the same way, so the history `created_at` itself is 5½ hours behind. History is probably saved with UTC (a DB default like `CURRENT_TIMESTAMP` or a raw insert) while comments are saved in IST (Asia/Kolkata). The daily report `updated_at` (2.7) may have the same cause.
Can history be saved the same way as comments (IST / Laravel `now()`), existing rows checked, and every date-time sent with its zone (ISO 8601 with `Z` or `+05:30`)?
Answer:

## 2. Daily Report

**2.1 ✅ Daily report submit — fixed (1 Dec)**
`POST /api/reports` with `{"data":{"tasks":"...","decisions":"...","notes":"..."}}` answers "Admin only" for a staff account.
Can staff submit and edit their own report? Which route should mobile use?
Answer: Fixed (1 Dec). Staff can submit their daily report.

**2.2 ❓ Report date**
The app sends `{"date": "2026-11-25", "data": {...}}`. The Postman request sends no date.
What is the date field called? Can staff submit or edit a report for a past date?
Answer:

**2.3 ❓ Edit report**
Is editing done with the same `POST /api/reports`, or is there a separate update endpoint?
Answer:

**2.4 ⚠️ "My recent reports"**
There is only `/reports/summary?date=` (all staff, one date). The app calls it 7 times and finds the user's report by **name**, then by **role** if two staff share a name. It still fails if two staff have the same name and role.
Note: the `id` in each row (e.g. `2611`) is the **report** id, not the staff id (Dr.RAKHI's staff id is `2`), so it cannot identify the author.
Can we get `GET /api/reports/my?days=7`, or at least a `staff_id` on each report row?
Answer:

**2.5 ✅ Time format — answered (30 Nov)**
`/reports/summary` rows have `"time": "01:00 PM"`, plus `submitted_at` / `updated_at`. The app already reads this format.

**2.6 ❓ Report fields differ by role**
Seen in `/reports/summary` (30 Nov): `report_data` depends on the role — secretary: `payments, tickets_handled, license_updates, followups, notes`; support: `tickets_handled, tickets_resolved, avg_response_time, escalation_count, escalation_details, notes`. The mobile form only has the developer fields (`tasks, decisions, notes`).
Can we get the list of report fields for each role (or an endpoint that returns the form fields for the logged-in user)? Which roles will use the mobile app?
Answer:

**2.7 ❓ `updated_at` is 5½ hours off**
Example row: `submitted_at` `2026-11-24T07:30:01Z` but `updated_at` `2026-11-24T02:00:01Z` (before it was submitted). It looks like `updated_at` is saved in IST but labelled UTC. (Small backend bug; the app does not use `updated_at`.)
Answer:

## 3. Staff Section (HR) – connected to the API

**3.1 ⛔ HR endpoints**
Postman has `/staff` and `/team`. Tested 28 Nov: `GET /api/staff` works for a staff account (200), but it only returns the staff **directory** (`id, name, role, role_label, mobile, telegram_id, active`) – none of the HR fields below. Which endpoints give the logged-in staff member's:
- ~~Profile~~ ✅ `GET /api/profile` (connected 1 Dec). Not in the reply: **marital status** and the **work/office location** (`city`/`state` are the home address) — can they be added?
- ~~Leave balances / Leave requests~~ ✅ `GET /api/leaves/my` (connected 1 Dec). **Bug (1 Dec):** the reply says `"year": 2025` and `"leaves": []`, but the web shows 3 leave requests in 2026 for the same staff member (2 pending, 1 approved, 1 day used). `?year=2026` works (tested 1 Dec), so the app always sends `?year=`. Please still make the current year the default.
- ~~Apply for leave~~ ✅ `POST /api/leaves` with `leave_type` (the name, e.g. "Casual Leave"), `from_date`, `to_date`, `reason` (connected 1 Dec; please confirm these body fields)
- ~~Attendance: today, a month's records, monthly summary, yearly totals~~ ✅ `GET /api/attendance/my?month=10&year=2026` (connected 30 Nov; the yearly chart asks each month)
- ~~Check in / check out~~ ✅ `POST /api/attendance/check-in` and `/check-out` (connected 30 Nov). Refusals seen: "Attendance already marked as present for today", "You have not checked in today". Still needed: a sample **success** reply.
- ~~Yearly leave days per month~~ ✅ counted in the app from `/leaves/my`

Please share a sample JSON response for each.
Answer:

**3.2 ❓ Leave types and allowances**
Are the leave types always Annual (12), Sick (5) and Casual (12), or do they come from the API?
Answer:

**3.3 ✅ Cancel a leave request — answered (1 Dec)**
The web leave table has an "Action" column. Can staff cancel a pending request? Which endpoint?
Answer (1 Dec): Yes — staff can cancel a **pending** request (web: "Cancel Leave Request" popup). The app UI is built (Cancel on pending requests + the same popup). Endpoint (1 Dec): `/api/leaves/{id}/cancel` → `{"ok": true, "message": "Leave request cancelled"}`. Method: `POST` (confirmed). Connected in the app.

**3.4 ✅ Change PIN — answered (30 Nov)**
Found on the web (30 Nov): "Change Password" posts a form to the **web route**
`POST /hr/staff-section/profile/password` with fields `new_pin` and `new_pin_confirmation`, then redirects (302) back to the profile.
That route uses the browser session and CSRF `_token`, so the mobile app (Bearer token) cannot use it — same situation as create task (1.1).
Please add an API route, for example `POST /api/profile/pin` with `{"new_pin":"xxxx","new_pin_confirmation":"xxxx"}` and a JSON response, and tell us whether the current token stays valid after the change. The app popup and rules (exactly 4 digits, both match) are already built.
Answer: `POST /api/auth/change-pin` with `{"new_pin", "new_pin_confirmation"}` returns `{"ok": true, "message": "PIN changed successfully"}`. Connected in the app and tested on a phone (30 Nov). The current token stays valid after the change (the user stays logged in).

**3.5 ❓ Where does attendance come from?**
On the web, today shows "Present" with `--:--` check-in and check-out times. Does attendance come from a biometric device or HR, not the Check In button? What should the mobile Check In button do?
Answer:

**3.6 ❓ Location check for Check In**
Does Check In need GPS or office Wi-Fi to prove the user is at Cyber Park? (If yes, the app needs location permission.)
Answer:

**3.7 ❓ Present is more than working days**
The web shows Present 22 against Working Days 20. Is that intended or a bug?
Answer:

## 4. Assets – connected to the API (except the dashboard)

**4.1 ⛔ Assets endpoints**
There are no Assets routes in the Postman collection. Which endpoints give:
- ~~Dashboard numbers~~ ✅ found the web route `GET /assets/api/dashboard` (used by the web Assets page, 30 Nov). **Tested 30 Nov: it does not accept the app Bearer token** (web session only). Please add the same reply under `/api`, e.g. `GET /api/assets/dashboard` (Sanctum token), like `/api/assets/my`. **Tested 1 Dec: `GET /api/assets/dashboard` → 404 (route not found)**, so it does not exist yet. Register it before `/api/assets/{id}` (or limit `{id}` to numbers).
- ~~My assets (assigned to the logged-in user)~~ ✅ `GET /api/assets/my` (connected 30 Nov)
- ~~Asset list with search and filters~~ ✅ `GET /api/assets?search=&type=&status=&assigned_to=<staff id>` (admin only; connected 1 Dec). Still needed: a sample reply, and does it page (which parameters)?
- ~~Filter options~~ ✅ types come from the asset list; owners from `GET /api/staff` (id → name)
- ~~One asset's full details~~ ✅ `GET /api/assets/{id}` (connected 1 Dec). Still needed: a sample with **repairs** and **checkups** rows (both were empty), and is there an assignment history (only the current `assigned_to` is sent)?

Please share a sample JSON response for each.
Answer:

**4.2 ✅ Who can see assets? — answered (1 Dec)**
Can every staff member see all 144 assets, or only admins? Should staff see only "My Assets"?
Answer: The full list (`GET /api/assets`) is admin only. Staff see the overview and My Assets; the app shows All Assets and the owner filter to admins only. Still to confirm: the exact role value an admin gets at login (the app accepts `admin`, `super_admin`, `superadmin`).

**4.3 ✅ QR Labels and Map QR on mobile — not needed (1 Dec)**
What does a QR label contain (only the code like `GL-0001`, or a URL)? Which endpoints list labels, list mappings and map a label to an asset? Can staff map labels, or only admins?
Answer: QR codes are for the web only; all QR features were removed from the mobile app (1 Dec).

## 5. Security

**5.1 ⛔ Tokens in the Postman collection**
The shared Postman collection contains live Bearer tokens for `hq.getlead.co.uk` and a real mobile number with its PIN.
Please revoke those tokens, change that PIN, and store tokens as a Postman environment variable that is not exported.
Answer:

## 6. Clean-up after testing

- Delete test data on the live server: tasks 274–279, "Test from web", "Test from web 2", and leave request 156 if it was a test.
