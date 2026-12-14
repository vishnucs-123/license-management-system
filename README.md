# LicenseHub: License Management System and Self-Service Portal

An enterprise-style web application for managing software licenses: tracking inventory and usage, allocating seats to employees, handling requests and approvals, renewals, expiry alerts, reporting and audit trails.

> **Status: in active development.** Built phase by phase and pushed daily. See the [roadmap](#roadmap) for what is done.

## Problem statement

Organizations buy software licenses in bulk, but tracking who has which license, when it expires, and who approved it is usually done in spreadsheets. This leads to wasted seats, expired licenses in use, no audit trail, and slow approval cycles. LicenseHub centralizes this into one secure, role-based system.

## Features

**Admin**
- Software catalog and license inventory (vendor, type, seats, cost, expiry)
- Employee and department management
- Direct allocation and revocation of licenses
- Dashboard with utilization and department-wise usage charts
- Reports and full audit log

**Manager**
- View and act on requests from direct reports only
- Approve or reject with comments (a reason is required for rejection)
- Monitor team license usage

**Employee**
- Browse the software catalog and request licenses with a business justification
- Track request status, assigned licenses and expiry alerts
- Request renewals or cancellations
- In-app and email notifications

**Business rules enforced on the server**
- Seats are never over-allocated, even under concurrent requests
- Expired licenses are never allocated
- No duplicate active assignment of the same software to the same employee
- Users cannot approve their own requests
- Every status transition is validated by a state machine
- Allocation and revocation run in database transactions, with a complete audit history

## Tech stack

| Layer | Technology |
|---|---|
| Backend | Java 21, Spring Boot 4, Spring MVC, Spring Security, JWT, Spring Data JPA, Hibernate, Maven |
| Frontend | React, Vite, JavaScript, Bootstrap 5, Bootstrap Icons, Axios, React Router, Chart.js |
| Database | MySQL 8.4, Flyway migrations |
| Testing | JUnit 5, Mockito, Testcontainers, Postman |
| DevOps | Docker, Docker Compose, MailHog (local email), GitHub Actions |
| Deployment | Vercel (frontend), Java hosting platform with managed MySQL (backend) |

## Architecture

```
React + Bootstrap 5 (SPA)
        |  REST / JSON over HTTPS (JWT)
        v
Spring Boot API  (controller -> service -> repository)
        |  JPA / Hibernate
        v
MySQL (schema managed by Flyway)
```

Backend packages: `config`, `security`, `entity`, `dto`, `mapper`, `repository`, `service`, `controller`, `exception`, `scheduler`, `audit`, `util`.

## Project structure

```
licensehub/
├── backend/             Spring Boot application
├── frontend/            React + Vite application
├── docs/                Diagrams, API docs, design notes
├── docker-compose.yml   MySQL and MailHog for local development
├── .env.example         Environment variable template
└── README.md
```

## Getting started (local)

### Prerequisites

- JDK 21
- Node.js 20 or newer
- Docker Desktop
- Git

### 1. Clone

```bash
git clone https://github.com/<your-username>/licensehub.git
cd licensehub
```

### 2. Configure environment

Copy the example file and set your own values:

```bash
cp .env.example .env
```

Create `frontend/.env`:

```
VITE_API_URL=http://localhost:8080/api/v1
```

### 3. Start MySQL and MailHog

```bash
docker compose up -d
```

- MySQL: `localhost:3307`
- MailHog UI: http://localhost:8025

### 4. Run the backend

Make sure `JAVA_HOME` points to JDK 21.

```bash
cd backend
./mvnw spring-boot:run        # Windows: .\mvnw.cmd spring-boot:run
```

Health check: http://localhost:8080/api/v1/ping

### 5. Run the frontend

```bash
cd frontend
npm install
npm run dev
```

Open the URL printed by Vite (configured to http://localhost:3000).

## Roadmap

| Phase | Scope | Status |
|---|---|---|
| 0 | Decisions, requirements, state machines | Done |
| 1 | Project setup: Spring Boot, React, Docker Compose | Done |
| 2 | Database design, Flyway scripts, seed data | Next |
| 3 | Core backend and REST APIs | Planned |
| 4 | Authentication and JWT security | Planned |
| 5 | Admin dashboard and management | Planned |
| 6 | Employee self-service portal | Planned |
| 7 | Manager approval workflow | Planned |
| 8 | Allocation, renewal, revocation, expiry job | Planned |
| 9 | Notifications, analytics, audit logs | Planned |
| 10 | Integration, testing, security review | Planned |
| 11 | Documentation, CI and deployment | Planned |

## Documentation

Detailed documentation (ER diagram, API reference, architecture notes) will be added under `docs/` as each phase is completed.

## Screenshots

Coming soon.

## Author

Built by **Vish** as a full stack portfolio project.

## License

This project is for learning and portfolio purposes.