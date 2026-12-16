-- =====================================================================
-- V2__seed.sql  |  Demo data for local development and portfolio demo
-- All demo accounts use the password:  Password@123   (BCrypt, cost 10)
-- Dates are relative to CURDATE() so expiry alerts always look fresh.
-- =====================================================================

INSERT INTO roles (id, name, description) VALUES
                                              (1, 'ADMIN',    'Full access: catalog, inventory, users, reports, audit logs'),
                                              (2, 'MANAGER',  'Approves team requests and monitors team license usage'),
                                              (3, 'EMPLOYEE', 'Browses catalog, requests licenses, views own assignments');

INSERT INTO departments (id, code, name, description) VALUES
                                                          (1, 'ENG', 'Engineering', 'Product and platform engineering'),
                                                          (2, 'HR',  'Human Resources', 'People operations and recruiting'),
                                                          (3, 'FIN', 'Finance', 'Accounting and procurement'),
                                                          (4, 'MKT', 'Marketing', 'Brand, content and growth'),
                                                          (5, 'IT',  'IT Operations', 'Internal IT and license administration');

INSERT INTO users (id, employee_code, full_name, email, password_hash, role_id, department_id, manager_id, job_title, status) VALUES
                                                                                                                                  (1, 'EMP001', 'Aarav Sharma',   'admin@licensehub.test',         '$2a$10$13umXYKQYb2rkFEvUWgXWOVm0tCwOZF/vRRPjYuxuPb7El/1xJWg.', 1, 5, NULL, 'IT Administrator',     'ACTIVE'),
                                                                                                                                  (2, 'EMP002', 'Meera Joshi',    'manager.eng@licensehub.test',   '$2a$10$13umXYKQYb2rkFEvUWgXWOVm0tCwOZF/vRRPjYuxuPb7El/1xJWg.', 2, 1, 1,    'Engineering Manager', 'ACTIVE'),
                                                                                                                                  (3, 'EMP003', 'Rohan Desai',    'manager.mkt@licensehub.test',   '$2a$10$13umXYKQYb2rkFEvUWgXWOVm0tCwOZF/vRRPjYuxuPb7El/1xJWg.', 2, 4, 1,    'Marketing Manager',   'ACTIVE'),
                                                                                                                                  (4, 'EMP004', 'Arjun Rao',      'arjun.rao@licensehub.test',     '$2a$10$13umXYKQYb2rkFEvUWgXWOVm0tCwOZF/vRRPjYuxuPb7El/1xJWg.', 3, 1, 2,    'Software Engineer',   'ACTIVE'),
                                                                                                                                  (5, 'EMP005', 'Priya Nair',     'priya.nair@licensehub.test',    '$2a$10$13umXYKQYb2rkFEvUWgXWOVm0tCwOZF/vRRPjYuxuPb7El/1xJWg.', 3, 1, 2,    'Software Engineer',   'ACTIVE'),
                                                                                                                                  (6, 'EMP006', 'Rahul Verma',    'rahul.verma@licensehub.test',   '$2a$10$13umXYKQYb2rkFEvUWgXWOVm0tCwOZF/vRRPjYuxuPb7El/1xJWg.', 3, 1, 2,    'QA Engineer',         'ACTIVE'),
                                                                                                                                  (7, 'EMP007', 'Sneha Kulkarni', 'sneha.kulkarni@licensehub.test','$2a$10$13umXYKQYb2rkFEvUWgXWOVm0tCwOZF/vRRPjYuxuPb7El/1xJWg.', 3, 4, 3,    'Content Designer',    'ACTIVE'),
                                                                                                                                  (8, 'EMP008', 'Karthik Reddy',  'karthik.reddy@licensehub.test', '$2a$10$13umXYKQYb2rkFEvUWgXWOVm0tCwOZF/vRRPjYuxuPb7El/1xJWg.', 3, 4, 3,    'Growth Analyst',      'ACTIVE');

INSERT INTO software_products (id, name, vendor, category, version, description, website_url, created_by) VALUES
                                                                                                              (1, 'Microsoft 365 Business', 'Microsoft',  'Productivity',  '2026',   'Office apps, Teams, OneDrive and Exchange mailbox.',        'https://www.microsoft.com/microsoft-365', 1),
                                                                                                              (2, 'IntelliJ IDEA Ultimate', 'JetBrains',  'Development',   '2026.3', 'IDE for Java, Kotlin and enterprise frameworks.',           'https://www.jetbrains.com/idea',           1),
                                                                                                              (3, 'Adobe Creative Cloud',   'Adobe',      'Design',        '2026',   'Photoshop, Illustrator, Premiere Pro and more.',            'https://www.adobe.com/creativecloud.html', 1),
                                                                                                              (4, 'Slack Business+',        'Salesforce', 'Collaboration', NULL,     'Team messaging and channels.',                              'https://slack.com',                        1),
                                                                                                              (5, 'Zoom Workplace',         'Zoom',       'Collaboration', NULL,     'Video meetings and webinars.',                              'https://zoom.us',                          1),
                                                                                                              (6, 'Figma Professional',     'Figma',      'Design',        NULL,     'Collaborative interface design tool.',                      'https://www.figma.com',                    1),
                                                                                                              (7, 'Postman Enterprise',     'Postman',    'Development',   NULL,     'API design, testing and documentation platform.',           'https://www.postman.com',                  1),
                                                                                                              (8, 'Tableau Creator',        'Salesforce', 'Analytics',     '2026',   'Business intelligence and dashboards.',                     'https://www.tableau.com',                  1);

-- assigned_seats matches the ACTIVE assignments seeded below
--   1 M365 8/50 | 2 IntelliJ 3/10 expiring soon | 3 Adobe 1/5
--   4 Slack 8/100 | 5 Zoom EXPIRED | 6 Figma 2/2 FULL
--   7 Postman 2/10 perpetual | 8 Tableau SUSPENDED
INSERT INTO licenses
(id, product_id, license_key, license_type, total_seats, assigned_seats, vendor_invoice_no,
 purchase_date, start_date, expiry_date, cost_amount, currency, status, notes, created_by) VALUES
                                                                                               (1, 1, 'M365-DEMO-0001',  'SUBSCRIPTION', 50,  8, 'INV-2026-0101',
                                                                                                DATE_SUB(CURDATE(), INTERVAL 65 DAY),  DATE_SUB(CURDATE(), INTERVAL 65 DAY),  DATE_ADD(CURDATE(), INTERVAL 300 DAY), 420000.00, 'INR', 'ACTIVE',        'Annual company-wide plan', 1),
                                                                                               (2, 2, 'IDEA-DEMO-0002',  'SUBSCRIPTION', 10,  3, 'INV-2026-0102',
                                                                                                DATE_SUB(CURDATE(), INTERVAL 345 DAY), DATE_SUB(CURDATE(), INTERVAL 345 DAY), DATE_ADD(CURDATE(), INTERVAL 20 DAY),   85000.00, 'INR', 'EXPIRING_SOON', 'Renewal due this month',    1),
                                                                                               (3, 3, 'ADOBE-DEMO-0003', 'SUBSCRIPTION',  5,  1, 'INV-2026-0103',
                                                                                                DATE_SUB(CURDATE(), INTERVAL 165 DAY), DATE_SUB(CURDATE(), INTERVAL 165 DAY), DATE_ADD(CURDATE(), INTERVAL 200 DAY), 150000.00, 'INR', 'ACTIVE',        NULL, 1),
                                                                                               (4, 4, 'SLACK-DEMO-0004', 'SUBSCRIPTION', 100, 8, 'INV-2026-0104',
                                                                                                DATE_SUB(CURDATE(), INTERVAL 215 DAY), DATE_SUB(CURDATE(), INTERVAL 215 DAY), DATE_ADD(CURDATE(), INTERVAL 150 DAY), 240000.00, 'INR', 'ACTIVE',        NULL, 1),
                                                                                               (5, 5, 'ZOOM-DEMO-0005',  'SUBSCRIPTION', 25,  0, 'INV-2025-0099',
                                                                                                DATE_SUB(CURDATE(), INTERVAL 375 DAY), DATE_SUB(CURDATE(), INTERVAL 375 DAY), DATE_SUB(CURDATE(), INTERVAL 10 DAY),   60000.00, 'INR', 'EXPIRED',       'Lapsed, renewal pending procurement', 1),
                                                                                               (6, 6, 'FIGMA-DEMO-0006', 'SUBSCRIPTION',  2,  2, 'INV-2026-0105',
                                                                                                DATE_SUB(CURDATE(), INTERVAL 245 DAY), DATE_SUB(CURDATE(), INTERVAL 245 DAY), DATE_ADD(CURDATE(), INTERVAL 120 DAY),  30000.00, 'INR', 'ACTIVE',        'All seats in use: good for demoing the no-seats flow', 1),
                                                                                               (7, 7, 'PMAN-DEMO-0007',  'PERPETUAL',    10,  2, 'INV-2026-0106',
                                                                                                DATE_SUB(CURDATE(), INTERVAL 100 DAY), DATE_SUB(CURDATE(), INTERVAL 100 DAY), NULL,                                    95000.00, 'INR', 'ACTIVE',        NULL, 1),
                                                                                               (8, 8, 'TABL-DEMO-0008',  'SUBSCRIPTION',  3,  0, 'INV-2026-0107',
                                                                                                DATE_SUB(CURDATE(), INTERVAL 135 DAY), DATE_SUB(CURDATE(), INTERVAL 135 DAY), DATE_ADD(CURDATE(), INTERVAL 230 DAY), 180000.00, 'INR', 'SUSPENDED',     'Suspended pending security review', 1);

-- Requests part 1 (NEW). The RENEWAL request needs an assignment id,
-- so it is inserted after the assignments.
INSERT INTO license_requests
(id, requester_id, product_id, request_type, status, justification, reviewer_id, review_comment, rejection_reason, reviewed_at, fulfilled_at) VALUES
                                                                                                                                                  (1, 4, 2, 'NEW', 'FULFILLED',       'Need the Ultimate edition for Spring and database tooling on the licensing project.', 2, 'Approved, needed for project work.', NULL, DATE_SUB(NOW(6), INTERVAL 40 DAY), DATE_SUB(NOW(6), INTERVAL 40 DAY)),
                                                                                                                                                  (2, 7, 6, 'NEW', 'FULFILLED',       'Designing landing pages for the Q1 campaign.',                                       3, NULL, NULL, DATE_SUB(NOW(6), INTERVAL 30 DAY), DATE_SUB(NOW(6), INTERVAL 30 DAY)),
                                                                                                                                                  (3, 5, 3, 'NEW', 'PENDING',         'Need Illustrator to produce architecture diagrams for the engineering handbook.',    NULL, NULL, NULL, NULL, NULL),
                                                                                                                                                  (4, 6, 8, 'NEW', 'PENDING',         'Build QA metrics dashboards for the release readiness review.',                      NULL, NULL, NULL, NULL, NULL),
                                                                                                                                                  (5, 8, 3, 'NEW', 'REJECTED',        'Want to try Photoshop for social media images.',                                     3, NULL, 'Canva already covers this need; no Adobe seat budget this quarter.', DATE_SUB(NOW(6), INTERVAL 12 DAY), NULL),
                                                                                                                                                  (6, 5, 6, 'NEW', 'FAILED_NO_SEATS', 'Prototype the admin console screens.',                                               2, 'Approved, but check seat availability.', NULL, DATE_SUB(NOW(6), INTERVAL 5 DAY), NULL),
                                                                                                                                                  (7, 6, 7, 'NEW', 'CANCELLED',       'Needed Postman for API testing but now using the team workspace.',                   NULL, NULL, NULL, NULL, NULL),
                                                                                                                                                  (8, 2, 7, 'NEW', 'PENDING',         'Need Postman Enterprise to manage shared API collections for my team.',              NULL, NULL, NULL, NULL, NULL);

-- Assignments: IDs 1-8 M365 | 9-16 Slack | 17-20 IntelliJ | 21-22 Figma
--              23-24 Adobe  | 25-26 Postman | 27 Zoom
INSERT INTO license_assignments (id, license_id, product_id, user_id, request_id, assigned_by, assigned_at, expires_at, status) VALUES
                                                                                                                                    (1,  1, 1, 1, NULL, 1, DATE_SUB(NOW(6), INTERVAL 60 DAY), DATE_ADD(CURDATE(), INTERVAL 300 DAY), 'ACTIVE'),
                                                                                                                                    (2,  1, 1, 2, NULL, 1, DATE_SUB(NOW(6), INTERVAL 60 DAY), DATE_ADD(CURDATE(), INTERVAL 300 DAY), 'ACTIVE'),
                                                                                                                                    (3,  1, 1, 3, NULL, 1, DATE_SUB(NOW(6), INTERVAL 60 DAY), DATE_ADD(CURDATE(), INTERVAL 300 DAY), 'ACTIVE'),
                                                                                                                                    (4,  1, 1, 4, NULL, 1, DATE_SUB(NOW(6), INTERVAL 60 DAY), DATE_ADD(CURDATE(), INTERVAL 300 DAY), 'ACTIVE'),
                                                                                                                                    (5,  1, 1, 5, NULL, 1, DATE_SUB(NOW(6), INTERVAL 60 DAY), DATE_ADD(CURDATE(), INTERVAL 300 DAY), 'ACTIVE'),
                                                                                                                                    (6,  1, 1, 6, NULL, 1, DATE_SUB(NOW(6), INTERVAL 60 DAY), DATE_ADD(CURDATE(), INTERVAL 300 DAY), 'ACTIVE'),
                                                                                                                                    (7,  1, 1, 7, NULL, 1, DATE_SUB(NOW(6), INTERVAL 60 DAY), DATE_ADD(CURDATE(), INTERVAL 300 DAY), 'ACTIVE'),
                                                                                                                                    (8,  1, 1, 8, NULL, 1, DATE_SUB(NOW(6), INTERVAL 60 DAY), DATE_ADD(CURDATE(), INTERVAL 300 DAY), 'ACTIVE'),
                                                                                                                                    (9,  4, 4, 1, NULL, 1, DATE_SUB(NOW(6), INTERVAL 60 DAY), DATE_ADD(CURDATE(), INTERVAL 150 DAY), 'ACTIVE'),
                                                                                                                                    (10, 4, 4, 2, NULL, 1, DATE_SUB(NOW(6), INTERVAL 60 DAY), DATE_ADD(CURDATE(), INTERVAL 150 DAY), 'ACTIVE'),
                                                                                                                                    (11, 4, 4, 3, NULL, 1, DATE_SUB(NOW(6), INTERVAL 60 DAY), DATE_ADD(CURDATE(), INTERVAL 150 DAY), 'ACTIVE'),
                                                                                                                                    (12, 4, 4, 4, NULL, 1, DATE_SUB(NOW(6), INTERVAL 60 DAY), DATE_ADD(CURDATE(), INTERVAL 150 DAY), 'ACTIVE'),
                                                                                                                                    (13, 4, 4, 5, NULL, 1, DATE_SUB(NOW(6), INTERVAL 60 DAY), DATE_ADD(CURDATE(), INTERVAL 150 DAY), 'ACTIVE'),
                                                                                                                                    (14, 4, 4, 6, NULL, 1, DATE_SUB(NOW(6), INTERVAL 60 DAY), DATE_ADD(CURDATE(), INTERVAL 150 DAY), 'ACTIVE'),
                                                                                                                                    (15, 4, 4, 7, NULL, 1, DATE_SUB(NOW(6), INTERVAL 60 DAY), DATE_ADD(CURDATE(), INTERVAL 150 DAY), 'ACTIVE'),
                                                                                                                                    (16, 4, 4, 8, NULL, 1, DATE_SUB(NOW(6), INTERVAL 60 DAY), DATE_ADD(CURDATE(), INTERVAL 150 DAY), 'ACTIVE'),
                                                                                                                                    (17, 2, 2, 4, 1,    1, DATE_SUB(NOW(6), INTERVAL 40 DAY), DATE_ADD(CURDATE(), INTERVAL 20 DAY),  'ACTIVE'),
                                                                                                                                    (18, 2, 2, 5, NULL, 1, DATE_SUB(NOW(6), INTERVAL 90 DAY), DATE_ADD(CURDATE(), INTERVAL 20 DAY),  'ACTIVE'),
                                                                                                                                    (19, 2, 2, 6, NULL, 1, DATE_SUB(NOW(6), INTERVAL 90 DAY), DATE_ADD(CURDATE(), INTERVAL 20 DAY),  'ACTIVE'),
                                                                                                                                    (21, 6, 6, 7, 2,    1, DATE_SUB(NOW(6), INTERVAL 30 DAY), DATE_ADD(CURDATE(), INTERVAL 120 DAY), 'ACTIVE'),
                                                                                                                                    (22, 6, 6, 8, NULL, 1, DATE_SUB(NOW(6), INTERVAL 30 DAY), DATE_ADD(CURDATE(), INTERVAL 120 DAY), 'ACTIVE'),
                                                                                                                                    (23, 3, 3, 7, NULL, 1, DATE_SUB(NOW(6), INTERVAL 50 DAY), DATE_ADD(CURDATE(), INTERVAL 200 DAY), 'ACTIVE'),
                                                                                                                                    (25, 7, 7, 4, NULL, 1, DATE_SUB(NOW(6), INTERVAL 45 DAY), NULL,                                  'ACTIVE'),
                                                                                                                                    (26, 7, 7, 5, NULL, 1, DATE_SUB(NOW(6), INTERVAL 45 DAY), NULL,                                  'ACTIVE');

-- History rows (revoked / returned / expired); these hold no seat
INSERT INTO license_assignments
(id, license_id, product_id, user_id, request_id, assigned_by, assigned_at, expires_at, status,
 revoked_by, revoked_at, revoke_reason, returned_at) VALUES
                                                         (20, 2, 2, 7, NULL, 1, DATE_SUB(NOW(6), INTERVAL 120 DAY), DATE_ADD(CURDATE(), INTERVAL 20 DAY), 'REVOKED',
                                                          1, DATE_SUB(NOW(6), INTERVAL 70 DAY), 'Moved to a non-development role', NULL),
                                                         (24, 3, 3, 6, NULL, 1, DATE_SUB(NOW(6), INTERVAL 100 DAY), DATE_ADD(CURDATE(), INTERVAL 200 DAY), 'RETURNED',
                                                          NULL, NULL, NULL, DATE_SUB(NOW(6), INTERVAL 55 DAY)),
                                                         (27, 5, 5, 4, NULL, 1, DATE_SUB(NOW(6), INTERVAL 370 DAY), DATE_SUB(CURDATE(), INTERVAL 10 DAY), 'EXPIRED',
                                                          NULL, NULL, NULL, NULL);

-- Requests part 2: a RENEWAL request pointing at assignment 17
INSERT INTO license_requests
(id, requester_id, product_id, request_type, status, justification, target_assignment_id) VALUES
    (9, 4, 2, 'RENEWAL', 'PENDING', 'Subscription ends soon and I still need the IDE for the licensing project.', 17);

INSERT INTO notifications (user_id, type, title, message, related_entity_type, related_entity_id, is_read) VALUES
                                                                                                               (2, 'REQUEST_PENDING',  'New license request',            'Priya Nair requested Adobe Creative Cloud.',                 'LICENSE_REQUEST',    3,  FALSE),
                                                                                                               (2, 'REQUEST_PENDING',  'Renewal request',                'Arjun Rao requested a renewal of IntelliJ IDEA Ultimate.',   'LICENSE_REQUEST',    9,  FALSE),
                                                                                                               (1, 'REQUEST_PENDING',  'Manager request needs review',   'Meera Joshi requested Postman Enterprise.',                  'LICENSE_REQUEST',    8,  FALSE),
                                                                                                               (4, 'LICENSE_ASSIGNED', 'License assigned',               'IntelliJ IDEA Ultimate has been assigned to you.',           'LICENSE_ASSIGNMENT', 17, TRUE),
                                                                                                               (4, 'LICENSE_EXPIRING', 'License expiring soon',          'Your IntelliJ IDEA Ultimate license expires in 20 days.',    'LICENSE_ASSIGNMENT', 17, FALSE),
                                                                                                               (8, 'REQUEST_REJECTED', 'Request rejected',               'Your Adobe Creative Cloud request was rejected.',            'LICENSE_REQUEST',    5,  FALSE),
                                                                                                               (5, 'REQUEST_FAILED',   'Request could not be fulfilled', 'No Figma seats were available for your approved request.',   'LICENSE_REQUEST',    6,  FALSE),
                                                                                                               (1, 'LICENSE_EXPIRED',  'License expired',                'Zoom Workplace license has expired.',                        'LICENSE',            5,  FALSE);

INSERT INTO audit_logs (actor_id, actor_email, action, entity_type, entity_id, old_value, new_value, ip_address) VALUES
                                                                                                                     (1, 'admin@licensehub.test',       'LICENSE_CREATED',  'LICENSE',            2,  NULL,                  '{"product":"IntelliJ IDEA Ultimate","totalSeats":10}', '127.0.0.1'),
                                                                                                                     (2, 'manager.eng@licensehub.test', 'REQUEST_APPROVED', 'LICENSE_REQUEST',    1,  '{"status":"PENDING"}', '{"status":"APPROVED"}',                               '127.0.0.1'),
                                                                                                                     (1, 'admin@licensehub.test',       'LICENSE_ASSIGNED', 'LICENSE_ASSIGNMENT', 17, NULL,                  '{"userId":4,"licenseId":2}',                           '127.0.0.1'),
                                                                                                                     (3, 'manager.mkt@licensehub.test', 'REQUEST_REJECTED', 'LICENSE_REQUEST',    5,  '{"status":"PENDING"}', '{"status":"REJECTED"}',                               '127.0.0.1'),
                                                                                                                     (1, 'admin@licensehub.test',       'LICENSE_REVOKED',  'LICENSE_ASSIGNMENT', 20, '{"status":"ACTIVE"}',  '{"status":"REVOKED"}',                                '127.0.0.1');