# LicenseHub: Database Design

MySQL 8.4, InnoDB, utf8mb4. Schema managed by Flyway (`V1__schema.sql`, `V2__seed.sql`).

## ER diagram

```mermaid
erDiagram
    roles ||--o{ users : "has"
    departments ||--o{ users : "employs"
    users ||--o{ users : "manages (manager_id)"
    users ||--o{ refresh_tokens : "owns"
    users ||--o{ license_requests : "submits (requester_id)"
    users ||--o{ license_requests : "reviews (reviewer_id)"
    users ||--o{ license_assignments : "holds (user_id)"
    users ||--o{ notifications : "receives"
    users ||--o{ audit_logs : "performs (actor_id)"
    software_products ||--o{ licenses : "has pools"
    software_products ||--o{ license_requests : "requested for"
    licenses ||--o{ license_assignments : "supplies seats"
    license_requests ||--o| license_assignments : "fulfilled as (request_id)"
    license_assignments ||--o{ license_requests : "targeted by renewal/cancel"
```

## Relationships

| Relationship | Meaning |
|---|---|
| roles 1 to N users | Each user has exactly one role (ADMIN, MANAGER or EMPLOYEE). |
| departments 1 to N users | Used for department-wise usage reports. |
| users self reference manager_id | Manager hierarchy. A manager sees only requests from users whose manager_id is theirs. |
| software_products 1 to N licenses | One product can have several purchased pools. |
| licenses 1 to N license_assignments | Each assignment consumes one seat of one pool. |
| license_requests to license_assignments | A fulfilled request produces an assignment (request_id). |
| license_requests.target_assignment_id | RENEWAL and CANCELLATION requests point at the assignment they act on. |
| users 1 to N audit_logs | actor_email is a snapshot, so history survives user changes. |

## Rules enforced by the database

| Rule | Mechanism |
|---|---|
| Assigned seats never exceed total | CHECK on licenses |
| One ACTIVE assignment per user per product | Unique index on (user_id, product_id, active_flag) using a generated column |
| Assignment product matches its license | Composite FK (license_id, product_id) |
| Rejected requests need a reason | CHECK on license_requests |
| Nobody reviews their own request | CHECK (reviewer_id <> requester_id) |
| RENEWAL and CANCELLATION need a target | CHECK on license_requests |
| Valid statuses only | CHECK ... IN (...) on every status column |

## Rules left to the service layer

- Status transitions (for example REJECTED can never become APPROVED)
- A user cannot be their own manager
- Never allocate from EXPIRED or SUSPENDED licenses
- Managers see only their direct reports' requests
- Seat counting under concurrency (@Version plus a locking query)