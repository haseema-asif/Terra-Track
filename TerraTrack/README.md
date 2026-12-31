# TerraTrack — Field Force Scheduling and Tracking

TerraTrack is a field-force management application for planning customer-site jobs, assigning field staff, recording job outcomes, and viewing on-duty staff locations.

## Required stack
- Angular frontend
- ASP.NET Core Web API (C#)
- Dapper for all database access
- MySQL database
- Swagger/OpenAPI for live API documentation

## Planned roles
- **Administrator:** manages users and all master data.
- **Planner:** manages customers, sites, jobs, assignments, schedules, and operational views.
- **Field Staff:** views assigned jobs, updates permitted job statuses, submits reports, and shares location only while on duty.

## Project status
This repository currently contains the initial specification, architecture outline, job-state model, and database design. Application code will be added in small, testable increments.

## Planned repository layout
```text
TerraTrack/
├── frontend/                 # Angular application (to be generated)
├── backend/                  # ASP.NET Core API (to be generated)
├── database/
│   └── schema.sql            # Initial MySQL schema
├── docs/
│   ├── specification.md
│   ├── architecture.mmd
│   └── job-state.mmd
├── .gitignore
└── README.md
```

## Local setup
Setup instructions will be completed after the exact SDK and database versions are selected and the application is implemented. Do not use this README as a claim that the application is already runnable.
