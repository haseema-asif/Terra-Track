# TerraTrack — System Specification

## 1. Purpose
TerraTrack helps a service company plan daily field work and monitor job progress. Office users manage customers, sites, staff, and assignments. Field staff use a responsive interface to view assigned jobs, record outcomes, and submit reports from customer sites.

## 2. Users and permissions
- **Administrator:** manage users and roles; access all operational data.
- **Planner:** manage customers, sites, jobs, and assignments; view schedules, dashboard figures, and current on-duty positions. Cannot manage administrator accounts or change system role definitions.
- **Field Staff:** view their own assigned jobs; start, complete, or fail eligible jobs; submit reports for their jobs; send location pings only while on duty. Cannot view or modify another staff member's jobs or master data.

Authorization is enforced by the API on every protected request. Hiding a button in Angular is not treated as security.

## 3. In-scope functionality
1. Token-based login and role-based authorization.
2. CRUD for users, customers, sites, and jobs.
3. Assign each job to one field staff member for one date and time window.
4. Planner day and week schedule views, including unassigned jobs.
5. Field staff daily job list and job details.
6. Enforced job lifecycle: Created → Assigned → Started → Completed, or Failed with a reason.
7. Append-only job status history.
8. Job report with notes, at least one photo, and a captured customer signature image.
9. On-duty location updates and a current-positions endpoint for authorized office users.
10. Dashboard counts calculated by the server.
11. Loading, empty, and error states; client and server validation; confirmation for destructive actions; save feedback.
12. Swagger documentation served by the API.

## 4. Deliberately out of scope
- Staff skills matching or automatic assignment.
- Route optimization or navigation directions.
- Billing, invoicing, payroll, and payments.
- Continuous or off-duty tracking.
- Native mobile applications; the field interface is responsive web.
- Complex geofencing or background tracking when the browser is closed.

## 5. Core data model
- **User:** name, email/login identifier, password hash, role, active status.
- **Customer:** name and contact details.
- **Site:** customer, name (if needed), address, latitude, longitude, contact details (optional).
- **Job:** title, description, site, scheduled date, start/end time window, priority, assigned staff member (nullable until assigned), status, created/updated timestamps.
- **JobStatusHistory:** job, old status, new status, actor, timestamp, optional failure reason. Rows are inserted, never overwritten.
- **JobReport:** job, submitting staff member, notes, customer signature image path, submission timestamp.
- **JobReportPhoto:** report, stored photo path, upload timestamp. Separate rows allow one or more photos.
- **LocationPing:** staff member, latitude, longitude, timestamp, optional accuracy. Only accepted while the staff member is marked on duty.
- **StaffDutySession:** staff member, start time, end time. A ping must belong to an open duty session; this provides an auditable boundary for tracking.

Passwords are stored only as salted password hashes, never plaintext. Uploaded image bytes are stored outside relational columns (local upload storage for the demonstration); the database stores a relative storage key/path. File type and size are validated by the API.

## 6. Job status rules
- New jobs start as **Created**.
- A job can move from **Created** to **Assigned** only when a valid active field staff member is assigned.
- **Assigned** can move to **Started** by the assigned field staff member.
- **Started** can move to **Completed** only after a valid report is submitted (notes, at least one photo, and signature).
- **Assigned** or **Started** can move to **Failed** with a non-empty reason. (The API will enforce the selected allowed transitions consistently.)
- Completed and Failed are terminal states in this version; they cannot be started or completed again.
- Every accepted transition creates a JobStatusHistory row in the same database transaction as the Job update.

## 7. Privacy and location tracking
TerraTrack collects staff coordinates, timestamps, and optional accuracy only during an explicitly started duty session. Field staff can see their duty status and stop sharing by ending the session. Planners and administrators can view current on-duty positions; field staff cannot view colleagues' positions. The demonstration dataset should use synthetic locations. A configurable retention period will be documented and applied to old location pings; the initial default proposal is 30 days, subject to instructor/team approval. Access to position data is role-restricted and should be logged.

## 8. Offline behaviour
The responsive field app will preserve an unsent report draft locally and show a clear pending/failed state when submission fails. It will retry only when the user requests retry or connectivity returns, and will avoid silently duplicating submissions by using a client-generated submission identifier. Location pings are not queued for later replay by default because delayed location data could be misleading; the UI will show that live sharing is paused while offline.

## 9. Concurrent assignment
The API will use a database transaction and a conditional update/version check so that only one planner can successfully assign or reassign a job at a time. A losing request receives a conflict response and the latest job state, rather than silently overwriting the other planner's assignment.

## 10. Validation and reliability
Angular validates required fields for immediate feedback. The API repeats validation and returns structured field-level errors. The API checks role permissions, job ownership, state transitions, valid coordinates, upload constraints, and duty-session state. The frontend provides loading, empty, and failed states for data screens and confirmation before destructive actions.

## 11. Architecture and technology choices
- Angular provides a component-based responsive web interface for office and field workflows.
- ASP.NET Core Web API provides HTTP endpoints, authentication, authorization, validation, and business rules.
- Dapper is used for all SQL access through repository classes/interfaces, as required.
- MySQL stores relational operational data and history.
- Swagger/OpenAPI exposes live API documentation from the running application.
- Image files are stored in a controlled upload directory for the local demonstration; only file keys/paths and metadata are stored in MySQL.

## 12. Main screens
| Screen | Purpose |
|---|---|
| Login | Authenticate and route the user to the correct role landing page. |
| Planner dashboard | Show completed, in-progress, overdue, and unassigned job counts. |
| Staff management | Create, edit, deactivate, and review staff accounts. |
| Customer management | Maintain customer contact records. |
| Site management | Maintain customer sites, addresses, and map coordinates. |
| Job management | Create, edit, assign, and review jobs. |
| Day schedule | See jobs and assignments for one day, including unassigned jobs. |
| Week schedule | Review workload across a week. |
| Live map | View the latest positions of staff with active duty sessions and their current jobs. |
| My jobs | Field staff see today's assigned jobs in scheduled order. |
| Job details | Show site, contact, time window, priority, and task instructions. |
| Job report | Capture notes, one or more photos, and customer signature. |
| Duty status | Start or stop location sharing and show the current state. |

## 13. Future work with another month
Potential extensions include stronger offline synchronization, push notifications, map clustering, audit exports, configurable retention, and automated integration tests. These are not required for the first version.
