# Getlead HQ Mobile – Open Backend Questions

Only the work still to do. Answered items have been removed; numbers stay the same as in earlier versions.
The mobile app is for **staff only**; admins use the web app. Base URL: `https://hq.getlead.co.uk/api`. All tests used a normal staff account's Bearer token.

Status: ⛔ blocks release · ⚠️ app works with a workaround · ❓ need information

---

## 1. Tasks

**1.5 ❓ Due date one day off on the web**
One task shows a due date of 9 Nov on the web, but the API returns 10 Nov. This looks like a timezone conversion on the web side. (Note for the web team.)
Answer:

## 2. Daily Report

**2.2 ❓ Report date**
The app sends `{"date": "2026-11-25", "data": {...}}`. The Postman request sends no date. (Reports cannot be edited after submitting.)
What is the date field called? Can staff submit a report for a missed past day?
Answer:

**2.4 ⚠️ "My recent reports"**
There is only `/reports/summary?date=` (all staff, one date). The app calls it 7 times and finds the user's report by **name**, then by **role** if two staff share a name. It still fails if two staff have the same name and role. The `id` in each row is the **report** id, not the staff id.
Can we get `GET /api/reports/my?days=7`, or at least a `staff_id` on each report row?
Answer:

**2.6 ❓ Report fields differ by role**
`report_data` depends on the role — secretary: `payments, tickets_handled, license_updates, followups, notes`; support: `tickets_handled, tickets_resolved, avg_response_time, escalation_count, escalation_details, notes`. The mobile form only has the developer fields (`tasks, decisions, notes`).
Can we get the report fields for each role (or an endpoint that returns the form fields for the logged-in user)? Which roles will use the mobile app?
Answer:

## 3. Staff Section (HR)

**3.1 ⚠️ HR details still missing**
- `GET /api/profile`: please add **marital status** and the **work/office location** (`city`/`state` are the home address).
- `POST /api/attendance/check-in` and `/check-out`: please share a sample **success** reply (only refusals have been seen).

Answer:

**3.7 ❓ Present is more than working days**
The web shows Present 22 against Working Days 20. Is that intended or a bug?
Answer:

## 4. Assets

**4.1 ❓ Asset details sample**
`GET /api/assets/{id}` (one of my assets): please share a sample with **repairs** and **checkups** rows (both were empty). Is there an assignment history (only the current `assigned_to` is sent)?
Answer:

## 5. Security

**5.1 ⛔ Tokens in the Postman collection**
The shared Postman collection contains live Bearer tokens for `hq.getlead.co.uk` and a real mobile number with its PIN.
Please revoke those tokens, change that PIN, and store tokens as a Postman environment variable that is not exported.
Answer:

## 6. Clean-up after testing

- Delete test data on the live server: tasks 274–279, "Test from web", "Test from web 2", and leave request 156 if it was a test.
