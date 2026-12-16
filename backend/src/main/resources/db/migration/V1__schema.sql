-- =====================================================================
-- V1__schema.sql  |  LicenseHub schema (MySQL 8.x, InnoDB, utf8mb4)
-- Managed by Flyway. Never edit after it has been applied; add V3, V4...
-- =====================================================================

CREATE TABLE roles (
                       id          BIGINT       NOT NULL AUTO_INCREMENT,
                       name        VARCHAR(20)  NOT NULL,
                       description VARCHAR(255) NULL,
                       PRIMARY KEY (id),
                       CONSTRAINT uq_roles_name UNIQUE (name),
                       CONSTRAINT ck_roles_name CHECK (name IN ('ADMIN', 'MANAGER', 'EMPLOYEE'))
) ENGINE = InnoDB;

CREATE TABLE departments (
                             id          BIGINT       NOT NULL AUTO_INCREMENT,
                             code        VARCHAR(10)  NOT NULL,
                             name        VARCHAR(100) NOT NULL,
                             description VARCHAR(255) NULL,
                             active      BOOLEAN      NOT NULL DEFAULT TRUE,
                             created_at  DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
                             updated_at  DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
                             created_by  BIGINT       NULL,
                             updated_by  BIGINT       NULL,
                             PRIMARY KEY (id),
                             CONSTRAINT uq_departments_code UNIQUE (code),
                             CONSTRAINT uq_departments_name UNIQUE (name)
) ENGINE = InnoDB;

CREATE TABLE users (
                       id            BIGINT       NOT NULL AUTO_INCREMENT,
                       employee_code VARCHAR(20)  NOT NULL,
                       full_name     VARCHAR(120) NOT NULL,
                       email         VARCHAR(150) NOT NULL,
                       password_hash VARCHAR(100) NOT NULL,
                       role_id       BIGINT       NOT NULL,
                       department_id BIGINT       NULL,
                       manager_id    BIGINT       NULL,
                       job_title     VARCHAR(100) NULL,
                       status        VARCHAR(15)  NOT NULL DEFAULT 'ACTIVE',
                       last_login_at DATETIME(6)  NULL,
                       created_at    DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
                       updated_at    DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
                       created_by    BIGINT       NULL,
                       updated_by    BIGINT       NULL,
                       PRIMARY KEY (id),
                       CONSTRAINT uq_users_email UNIQUE (email),
                       CONSTRAINT uq_users_employee_code UNIQUE (employee_code),
                       CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES roles (id),
                       CONSTRAINT fk_users_department FOREIGN KEY (department_id) REFERENCES departments (id),
                       CONSTRAINT fk_users_manager FOREIGN KEY (manager_id) REFERENCES users (id),
                       CONSTRAINT ck_users_status CHECK (status IN ('ACTIVE', 'INACTIVE', 'LOCKED'))
    -- "a user cannot be their own manager" is enforced in the service layer:
    -- MySQL forbids CHECK constraints that reference AUTO_INCREMENT columns.
) ENGINE = InnoDB;

CREATE INDEX idx_users_manager    ON users (manager_id);
CREATE INDEX idx_users_department ON users (department_id);
CREATE INDEX idx_users_role       ON users (role_id);
CREATE INDEX idx_users_status     ON users (status);

CREATE TABLE refresh_tokens (
                                id         BIGINT       NOT NULL AUTO_INCREMENT,
                                user_id    BIGINT       NOT NULL,
                                token_hash CHAR(64)     NOT NULL,
                                expires_at DATETIME(6)  NOT NULL,
                                revoked    BOOLEAN      NOT NULL DEFAULT FALSE,
                                created_at DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
                                ip_address VARCHAR(45)  NULL,
                                user_agent VARCHAR(255) NULL,
                                PRIMARY KEY (id),
                                CONSTRAINT uq_refresh_tokens_hash UNIQUE (token_hash),
                                CONSTRAINT fk_refresh_tokens_user FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE = InnoDB;

CREATE INDEX idx_refresh_tokens_user_expiry ON refresh_tokens (user_id, expires_at);

CREATE TABLE software_products (
                                   id          BIGINT       NOT NULL AUTO_INCREMENT,
                                   name        VARCHAR(150) NOT NULL,
                                   vendor      VARCHAR(100) NOT NULL,
                                   category    VARCHAR(60)  NOT NULL,
                                   version     VARCHAR(40)  NULL,
                                   description TEXT         NULL,
                                   website_url VARCHAR(255) NULL,
                                   status      VARCHAR(15)  NOT NULL DEFAULT 'ACTIVE',
                                   created_at  DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
                                   updated_at  DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
                                   created_by  BIGINT       NULL,
                                   updated_by  BIGINT       NULL,
                                   PRIMARY KEY (id),
                                   CONSTRAINT uq_software_products_name UNIQUE (name),
                                   CONSTRAINT ck_software_products_status CHECK (status IN ('ACTIVE', 'RETIRED'))
) ENGINE = InnoDB;

CREATE INDEX idx_software_products_category ON software_products (category);
CREATE INDEX idx_software_products_vendor   ON software_products (vendor);
CREATE INDEX idx_software_products_status   ON software_products (status);

-- available seats = total_seats - assigned_seats ; version = optimistic locking
CREATE TABLE licenses (
                          id                 BIGINT        NOT NULL AUTO_INCREMENT,
                          product_id         BIGINT        NOT NULL,
                          license_key        VARCHAR(255)  NULL,
                          license_type       VARCHAR(15)   NOT NULL,
                          total_seats        INT           NOT NULL,
                          assigned_seats     INT           NOT NULL DEFAULT 0,
                          vendor_invoice_no  VARCHAR(60)   NULL,
                          purchase_date      DATE          NOT NULL,
                          start_date         DATE          NOT NULL,
                          expiry_date        DATE          NULL,
                          cost_amount        DECIMAL(12,2) NOT NULL DEFAULT 0.00,
                          currency           CHAR(3)       NOT NULL DEFAULT 'INR',
                          status             VARCHAR(15)   NOT NULL DEFAULT 'ACTIVE',
                          notes              VARCHAR(500)  NULL,
                          version            BIGINT        NOT NULL DEFAULT 0,
                          created_at         DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
                          updated_at         DATETIME(6)   NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
                          created_by         BIGINT        NULL,
                          updated_by         BIGINT        NULL,
                          PRIMARY KEY (id),
                          CONSTRAINT uq_licenses_id_product UNIQUE (id, product_id),
                          CONSTRAINT fk_licenses_product FOREIGN KEY (product_id) REFERENCES software_products (id),
                          CONSTRAINT ck_licenses_type   CHECK (license_type IN ('PER_SEAT', 'SUBSCRIPTION', 'PERPETUAL', 'SITE')),
                          CONSTRAINT ck_licenses_status CHECK (status IN ('ACTIVE', 'EXPIRING_SOON', 'EXPIRED', 'SUSPENDED')),
                          CONSTRAINT ck_licenses_seats  CHECK (total_seats > 0 AND assigned_seats >= 0 AND assigned_seats <= total_seats),
                          CONSTRAINT ck_licenses_cost   CHECK (cost_amount >= 0),
                          CONSTRAINT ck_licenses_dates  CHECK (expiry_date IS NULL OR expiry_date >= start_date),
                          CONSTRAINT ck_licenses_expiry_required CHECK (license_type = 'PERPETUAL' OR expiry_date IS NOT NULL)
) ENGINE = InnoDB;

CREATE INDEX idx_licenses_product       ON licenses (product_id);
CREATE INDEX idx_licenses_status_expiry ON licenses (status, expiry_date);
CREATE INDEX idx_licenses_expiry        ON licenses (expiry_date);

-- product_id is stored redundantly so the DB can guarantee
-- "one ACTIVE assignment per user per product" (active_flag is 1 for ACTIVE,
-- NULL otherwise; NULLs never collide in a unique index).
-- The composite FK guarantees product_id always matches the license.
CREATE TABLE license_assignments (
                                     id            BIGINT       NOT NULL AUTO_INCREMENT,
                                     license_id    BIGINT       NOT NULL,
                                     product_id    BIGINT       NOT NULL,
                                     user_id       BIGINT       NOT NULL,
                                     request_id    BIGINT       NULL,
                                     assigned_by   BIGINT       NOT NULL,
                                     assigned_at   DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
                                     expires_at    DATE         NULL,
                                     status        VARCHAR(10)  NOT NULL DEFAULT 'ACTIVE',
                                     revoked_by    BIGINT       NULL,
                                     revoked_at    DATETIME(6)  NULL,
                                     revoke_reason VARCHAR(500) NULL,
                                     returned_at   DATETIME(6)  NULL,
                                     created_at    DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
                                     updated_at    DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
                                     active_flag   TINYINT GENERATED ALWAYS AS (CASE WHEN status = 'ACTIVE' THEN 1 ELSE NULL END) STORED,
                                     PRIMARY KEY (id),
                                     CONSTRAINT uq_assignment_one_active UNIQUE (user_id, product_id, active_flag),
                                     CONSTRAINT fk_assignments_license_product FOREIGN KEY (license_id, product_id)
                                         REFERENCES licenses (id, product_id),
                                     CONSTRAINT fk_assignments_user        FOREIGN KEY (user_id)     REFERENCES users (id),
                                     CONSTRAINT fk_assignments_assigned_by FOREIGN KEY (assigned_by) REFERENCES users (id),
                                     CONSTRAINT fk_assignments_revoked_by  FOREIGN KEY (revoked_by)  REFERENCES users (id),
                                     CONSTRAINT ck_assignments_status CHECK (status IN ('ACTIVE', 'REVOKED', 'EXPIRED', 'RETURNED')),
                                     CONSTRAINT ck_assignments_revoked CHECK (status <> 'REVOKED' OR (revoked_at IS NOT NULL AND revoked_by IS NOT NULL))
) ENGINE = InnoDB;

CREATE INDEX idx_assignments_license_status ON license_assignments (license_id, status);
CREATE INDEX idx_assignments_user_status    ON license_assignments (user_id, status);
CREATE INDEX idx_assignments_expires        ON license_assignments (status, expires_at);

-- RENEWAL and CANCELLATION must point at an existing assignment
-- (target_assignment_id; its FK is added by ALTER below: circular reference).
CREATE TABLE license_requests (
                                  id                   BIGINT       NOT NULL AUTO_INCREMENT,
                                  requester_id         BIGINT       NOT NULL,
                                  product_id           BIGINT       NOT NULL,
                                  request_type         VARCHAR(15)  NOT NULL DEFAULT 'NEW',
                                  status               VARCHAR(20)  NOT NULL DEFAULT 'PENDING',
                                  justification        TEXT         NOT NULL,
                                  target_assignment_id BIGINT       NULL,
                                  reviewer_id          BIGINT       NULL,
                                  review_comment       VARCHAR(500) NULL,
                                  rejection_reason     VARCHAR(500) NULL,
                                  reviewed_at          DATETIME(6)  NULL,
                                  fulfilled_at         DATETIME(6)  NULL,
                                  created_at           DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
                                  updated_at           DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
                                  PRIMARY KEY (id),
                                  CONSTRAINT fk_requests_requester FOREIGN KEY (requester_id) REFERENCES users (id),
                                  CONSTRAINT fk_requests_product   FOREIGN KEY (product_id)   REFERENCES software_products (id),
                                  CONSTRAINT fk_requests_reviewer  FOREIGN KEY (reviewer_id)  REFERENCES users (id),
                                  CONSTRAINT ck_requests_type   CHECK (request_type IN ('NEW', 'RENEWAL', 'CANCELLATION')),
                                  CONSTRAINT ck_requests_status CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED', 'CANCELLED', 'FULFILLED', 'FAILED_NO_SEATS')),
                                  CONSTRAINT ck_requests_reject_reason CHECK (status <> 'REJECTED' OR (rejection_reason IS NOT NULL AND CHAR_LENGTH(TRIM(rejection_reason)) > 0)),
                                  CONSTRAINT ck_requests_no_self_review CHECK (reviewer_id IS NULL OR reviewer_id <> requester_id),
                                  CONSTRAINT ck_requests_target CHECK (request_type = 'NEW' OR target_assignment_id IS NOT NULL)
) ENGINE = InnoDB;

ALTER TABLE license_requests
    ADD CONSTRAINT fk_requests_target_assignment
        FOREIGN KEY (target_assignment_id) REFERENCES license_assignments (id);

ALTER TABLE license_assignments
    ADD CONSTRAINT fk_assignments_request
        FOREIGN KEY (request_id) REFERENCES license_requests (id);

CREATE INDEX idx_requests_requester_status ON license_requests (requester_id, status);
CREATE INDEX idx_requests_status_created   ON license_requests (status, created_at);
CREATE INDEX idx_requests_product          ON license_requests (product_id);
CREATE INDEX idx_requests_reviewer         ON license_requests (reviewer_id);

CREATE TABLE notifications (
                               id                  BIGINT       NOT NULL AUTO_INCREMENT,
                               user_id             BIGINT       NOT NULL,
                               type                VARCHAR(40)  NOT NULL,
                               title               VARCHAR(150) NOT NULL,
                               message             VARCHAR(500) NOT NULL,
                               related_entity_type VARCHAR(40)  NULL,
                               related_entity_id   BIGINT       NULL,
                               is_read             BOOLEAN      NOT NULL DEFAULT FALSE,
                               created_at          DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
                               read_at             DATETIME(6)  NULL,
                               PRIMARY KEY (id),
                               CONSTRAINT fk_notifications_user FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE = InnoDB;

CREATE INDEX idx_notifications_user_read ON notifications (user_id, is_read, created_at);

-- Append-only. actor_email is a snapshot that survives user changes.
CREATE TABLE audit_logs (
                            id          BIGINT       NOT NULL AUTO_INCREMENT,
                            actor_id    BIGINT       NULL,
                            actor_email VARCHAR(150) NULL,
                            action      VARCHAR(60)  NOT NULL,
                            entity_type VARCHAR(40)  NOT NULL,
                            entity_id   BIGINT       NULL,
                            old_value   JSON         NULL,
                            new_value   JSON         NULL,
                            ip_address  VARCHAR(45)  NULL,
                            created_at  DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
                            PRIMARY KEY (id),
                            CONSTRAINT fk_audit_actor FOREIGN KEY (actor_id) REFERENCES users (id) ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE INDEX idx_audit_entity  ON audit_logs (entity_type, entity_id);
CREATE INDEX idx_audit_actor   ON audit_logs (actor_id, created_at);
CREATE INDEX idx_audit_created ON audit_logs (created_at);
CREATE INDEX idx_audit_action  ON audit_logs (action);