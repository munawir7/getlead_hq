# Getlead HQ Mobile – Open Backend Questions

Questions for the backend developer. Fill in the **Answer** line as you get replies.
Base URL: `https://hq.getlead.co.uk/api`. All tests used a normal staff account's Bearer token.

Status: ⛔ blocks release · ⚠️ app works with a workaround · ❓ need information

---

## 1. Tasks

**1.1 ⛔ Create task returns "Admin only" on the API route**
`POST /api/tasks` with `{"title":"Test","description":null,"assigned_to":null,"priority":"normal","due_date":null,"category":"other","project_id":null}` returns `{"ok": false, "error": "Admin only"}`. The web route `POST /tasks` works for the same account.
Can staff create tasks on the API route, like the web route?
Answer:

**1.2 ⛔ Priority update returns OK but is not saved**
`PUT /api/tasks/{id}` with `{"priority":"high"}` returns `200 {"ok": true}`, but `GET /api/tasks/{id}` still shows the old priority. `status` on the same endpoint saves correctly, and the web route saves priority correctly.
Is `priority` missing from the allowed/fillable fields on the API update?
Answer:

**1.3 ⚠️ Projects**
There is no projects list endpoint and no project field in the task JSON. The app uses fixed project ids for now.
Can we get `GET /api/projects` and a `project` / `project_id` field in the task JSON?
Answer:

**1.4 ⚠️ Dashboard counts**
`GET /api/dashboard/my` has no due-today or in-progress counts. The app counts them from the task list.
Can `tasks_due_today` and `tasks_in_progress` be added?
Answer:

**1.5 ❓ Due date one day off on the web**
One task shows a due date of 9 Nov on the web, but the API returns 10 Nov. This looks like a timezone conversion on the web side. (Note for the web team.)
Answer:

## 2. Daily Report

**2.1 ⛔ Submit returns "Admin only"**
`POST /api/reports` with `{"data":{"tasks":"...","decisions":"...","notes":"..."}}` answers "Admin only" for a staff account.
Can staff submit and edit their own report? Which route should mobile use?
Answer:

**2.2 ❓ Report date**
The app sends `{"date": "2026-11-25", "data": {...}}`. The Postman request sends no date.
What is the date field called? Can staff submit or edit a report for a past date?
Answer:

**2.3 ❓ Edit report**
Is editing done with the same `POST /api/reports`, or is there a separate update endpoint?
Answer:

**2.4 ⚠️ "My recent reports"**
There is only `/reports/summary?date=` (all staff, one date). The app calls it 7 times and finds the user's report by **name**, which breaks if two staff share a name.
Can we get `GET /api/reports/my?days=7`, or at least a `staff_id` on each report row?
Answer:

**2.5 ❓ Time format**
What format is the `time` field in `/reports/summary`? (For example `17:54:00`, a full datetime, or `05:54 PM`.)
Answer:

## 3. Staff Section (HR) – currently running on sample data

**3.1 ⛔ HR endpoints**
Postman has `/staff` and `/team`. Tested 28 Nov: `GET /api/staff` works for a staff account (200), but it only returns the staff **directory** (`id, name, role, role_label, mobile, telegram_id, active`) – none of the HR fields below. Which endpoints give the logged-in staff member's:
- Profile (employee id, department, location, joined date, email, phone, date of birth, gender, marital status, work location)
- Leave balances (type, used, total)
- Leave requests (type, from, to, days, reason, status)
- Apply for leave (request body?)
- Attendance: today, a month's records, monthly summary, yearly totals
- Check in / check out
- Yearly leave days per month (for the dashboard chart)

Please share a sample JSON response for each.
Answer:

**3.2 ❓ Leave types and allowances**
Are the leave types always Annual (12), Sick (5) and Casual (12), or do they come from the API?
Answer:

**3.3 ❓ Cancel a leave request**
The web leave table has an "Action" column. Can staff cancel a pending request? Which endpoint?
Answer:

**3.4 ⚠️ Change Password → which endpoint?**
Seen on the web (28 Nov): "Change Password" changes the **4-digit login PIN** (fields "New PIN (4 digits)" and "Confirm New PIN", no current PIN). The app has this built on sample data.
Still needed: the endpoint and request body (for example `PUT /api/profile/pin {"pin":"1234","pin_confirmation":"1234"}`), and whether the current token stays valid after the change.
Answer:

**3.5 ❓ Where does attendance come from?**
On the web, today shows "Present" with `--:--` check-in and check-out times. Does attendance come from a biometric device or HR, not the Check In button? What should the mobile Check In button do?
Answer:

**3.6 ❓ Location check for Check In**
Does Check In need GPS or office Wi-Fi to prove the user is at Cyber Park? (If yes, the app needs location permission.)
Answer:

**3.7 ❓ Present is more than working days**
The web shows Present 22 against Working Days 20. Is that intended or a bug?
Answer:

## 4. Assets – currently running on sample data

**4.1 ⛔ Assets endpoints**
There are no Assets routes in the Postman collection. Which endpoints give:
- Dashboard numbers: total, active, active value, in repair, repair cost, expired warranties, count per type, count per status
- My assets (assigned to the logged-in user)
- Asset list with search (name, brand, serial, tag), filters (type, status, owner) and pagination (page, page size, total)
- Filter options (list of types and owners)
- One asset's full details (the web "eye" action) – are there more fields than the list (history, checkups, documents)?

Please share a sample JSON response for each.
Answer:

**4.2 ❓ Who can see assets?**
Can every staff member see all 144 assets, or only admins? Should staff see only "My Assets"?
Answer:

**4.3 ❓ QR Labels and Map QR on mobile**
What does a QR label contain (only the code like `GL-0001`, or a URL)? Which endpoints list labels, list mappings and map a label to an asset? Can staff map labels, or only admins?
Answer:

## 5. Security

**5.1 ⛔ Tokens in the Postman collection**
The shared Postman collection contains live Bearer tokens for `hq.getlead.co.uk` and a real mobile number with its PIN.
Please revoke those tokens, change that PIN, and store tokens as a Postman environment variable that is not exported.
Answer:

## 6. Clean-up after testing

- Delete test data on the live server: tasks 274–279, "Test from web" and "Test from web 2".
