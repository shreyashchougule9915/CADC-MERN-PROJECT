CREATE DATABASE IF NOT EXISTS sunbeam_cms
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE sunbeam_cms;

-- 1. USERS
CREATE TABLE users (
    user_id        INT AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(100) NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE,
    password_hash  VARCHAR(255) NOT NULL,
    role           ENUM('admin', 'coordinator', 'staff') NOT NULL,
    status         ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    phone          VARCHAR(15) NULL,
    designation    VARCHAR(100) NULL,
    employee_code  VARCHAR(20) NULL UNIQUE,
    created_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at     TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 2. COURSES
CREATE TABLE courses (
    course_id            INT AUTO_INCREMENT PRIMARY KEY,
    course_code          VARCHAR(30) NOT NULL UNIQUE,
    course_name          VARCHAR(100) NOT NULL,
    description          TEXT NULL,
    batch_name           VARCHAR(50) NULL,
    start_date           DATE NOT NULL,
    end_date             DATE NOT NULL,
    total_planned_hours  DECIMAL(8,2) NOT NULL,
    status               ENUM('upcoming', 'active', 'completed', 'archived') NOT NULL DEFAULT 'upcoming',
    created_by           INT NOT NULL,
    created_at           TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at           TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_courses_created_by
        FOREIGN KEY (created_by) REFERENCES users(user_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_courses_dates
        CHECK (end_date >= start_date),
    CONSTRAINT chk_courses_hours
        CHECK (total_planned_hours > 0)
) ENGINE=InnoDB;

-- 3. MODULES
CREATE TABLE modules (
    module_id       INT AUTO_INCREMENT PRIMARY KEY,
    course_id       INT NOT NULL,
    module_name     VARCHAR(100) NOT NULL,
    description     TEXT NULL,
    sequence_order  INT NOT NULL DEFAULT 1,
    planned_hours   DECIMAL(5,2) NOT NULL,
    status          ENUM('pending', 'in_progress', 'completed') NOT NULL DEFAULT 'pending',
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_modules_course_name
        UNIQUE (course_id, module_name),
    CONSTRAINT fk_modules_course
        FOREIGN KEY (course_id) REFERENCES courses(course_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_modules_hours
        CHECK (planned_hours > 0),
    CONSTRAINT chk_modules_sequence
        CHECK (sequence_order >= 1)
) ENGINE=InnoDB;

-- 4. SCHEDULES
CREATE TABLE schedules (
    schedule_id    INT AUTO_INCREMENT PRIMARY KEY,
    module_id      INT NOT NULL,
    staff_id       INT NOT NULL,
    created_by     INT NOT NULL,
    schedule_date  DATE NOT NULL,
    start_time     TIME NOT NULL,
    end_time       TIME NOT NULL,
    room           VARCHAR(50) NULL,
    topic          VARCHAR(255) NULL,
    session_type   ENUM('lecture', 'lab', 'workshop', 'tutorial', 'assessment') NOT NULL,
    status         ENUM('scheduled', 'completed', 'cancelled', 'rescheduled') NOT NULL DEFAULT 'scheduled',
    created_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at     TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_schedules_module
        FOREIGN KEY (module_id) REFERENCES modules(module_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_schedules_staff
        FOREIGN KEY (staff_id) REFERENCES users(user_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_schedules_created_by
        FOREIGN KEY (created_by) REFERENCES users(user_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_schedules_time
        CHECK (end_time > start_time),
    INDEX idx_schedules_staff_date (staff_id, schedule_date, start_time, end_time),
    INDEX idx_schedules_date_status (schedule_date, status)
) ENGINE=InnoDB;

-- 5. TEACHING LOGS
CREATE TABLE teaching_logs (
    log_id             INT AUTO_INCREMENT PRIMARY KEY,
    schedule_id        INT NOT NULL UNIQUE,
    actual_staff_id    INT NOT NULL,
    actual_start_time  DATETIME NOT NULL,
    actual_end_time    DATETIME NOT NULL,
    hours_completed    DECIMAL(5,2) NOT NULL,
    attendance_count   INT NOT NULL DEFAULT 0,
    topics_covered     TEXT NOT NULL,
    remarks            TEXT NULL,
    status             ENUM('pending', 'approved', 'rejected') NOT NULL DEFAULT 'pending',
    submitted_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    reviewed_by        INT NULL,
    review_remarks     TEXT NULL,
    reviewed_at        TIMESTAMP NULL DEFAULT NULL,
    updated_at         TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_logs_schedule
        FOREIGN KEY (schedule_id) REFERENCES schedules(schedule_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_logs_actual_staff
        FOREIGN KEY (actual_staff_id) REFERENCES users(user_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_logs_reviewed_by
        FOREIGN KEY (reviewed_by) REFERENCES users(user_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_logs_time
        CHECK (actual_end_time > actual_start_time),
    CONSTRAINT chk_logs_hours
        CHECK (hours_completed > 0),
    CONSTRAINT chk_logs_attendance
        CHECK (attendance_count >= 0),
    INDEX idx_logs_status (status),
    INDEX idx_logs_staff_status (actual_staff_id, status)
) ENGINE=InnoDB;

SHOW TABLES;

-- 1. USERS (IDs 1–6)

INSERT INTO users
    (name, email, password_hash, role, status, phone, designation, employee_code)
VALUES
    ('Dr. Rajesh Kulkarni', 'rajesh.kulkarni@sunbeam.edu', '$2b$10$demoHashAdmin000000000000000000000000000000000000000001', 'admin',       'active',   '9822011001', 'Center Director',       'EMP001'),
    ('Priya Deshmukh',      'priya.deshmukh@sunbeam.edu',  '$2b$10$demoHashCoord000000000000000000000000000000000000000002', 'coordinator', 'active',   '9822011002', 'Course Coordinator',    'EMP002'),
    ('Amit Sharma',         'amit.sharma@sunbeam.edu',     '$2b$10$demoHashStaff000000000000000000000000000000000000000003', 'staff',       'active',   '9822011003', 'Senior Faculty - Java', 'EMP003'),
    ('Neha Joshi',          'neha.joshi@sunbeam.edu',      '$2b$10$demoHashStaff000000000000000000000000000000000000000004', 'staff',       'active',   '9822011004', 'Faculty - Web Tech',    'EMP004'),
    ('Vikram Patil',        'vikram.patil@sunbeam.edu',    '$2b$10$demoHashStaff000000000000000000000000000000000000000005', 'staff',       'active',   '9822011005', 'Faculty - MERN Stack',  'EMP005'),
    ('Sneha Nair',          'sneha.nair@sunbeam.edu',      '$2b$10$demoHashStaff000000000000000000000000000000000000000006', 'staff',       'inactive', '9822011006', 'Guest Trainer',         'EMP006');

-- 2. COURSES (IDs 1–3)
INSERT INTO courses
    (course_code, course_name, description, batch_name, start_date, end_date, total_planned_hours, status, created_by)
VALUES
    ('PG-DAC-2026',    'PG Diploma in Advanced Computing', 'Full-time software engineering program covering Java, Web, and Databases.', 'Aug 2026 Batch', '2026-08-20', '2027-02-15', 900.00, 'active',   1),
    ('PG-DBDA-2026',   'PG Diploma in Big Data Analytics', 'Data engineering, Python, statistics, and big data technologies.',         'Feb 2027 Batch', '2027-02-01', '2027-07-30', 840.00, 'upcoming', 2),
    ('CDAC-MERN-2026', 'Full Stack MERN Bootcamp',         'Hands-on training covering Node.js, Express, React, and SQL/NoSQL APIs.',  'Dec 2026 Batch', '2026-12-01', '2027-01-31', 160.00, 'active',   1);

-- 3. MODULES (IDs 1–6)
INSERT INTO modules
    (course_id, module_name, description, sequence_order, planned_hours, status)
VALUES
    (1, 'Core Java',                    'OOP, Collections, Streams, Multithreading, and File I/O.',  1, 120.00, 'completed'),
    (1, 'Web Programming Technologies', 'HTML5, CSS3, JavaScript ES6+, and REST basics.',            2, 100.00, 'in_progress'),
    (1, 'Database Technologies',        'SQL, Normalization, Indexing, Joins, and Transactions.',    3,  90.00, 'pending'),
    (2, 'Python for Data Science',      'Python basics, NumPy, Pandas, and data visualization.',     1, 110.00, 'pending'),
    (3, 'Node.js & Express APIs',       'REST APIs, middleware, JWT auth, and database integration.',1,  80.00, 'in_progress'),
    (3, 'React Frontend Development',   'Components, hooks, routing, state management, and charts.',   2,  80.00, 'pending');

-- 4. SCHEDULES (IDs 1–8)
INSERT INTO schedules
    (module_id, staff_id, created_by, schedule_date, start_time, end_time, room, topic, session_type, status)
VALUES
    (1, 3, 2, '2026-12-15', '09:00:00', '12:00:00', 'Room 101', 'Streams API & Lambdas',          'lecture',    'completed'),
    (1, 3, 2, '2026-12-15', '13:00:00', '16:00:00', 'Lab A',    'Collections Hands-on Lab',       'lab',        'completed'),
    (2, 4, 2, '2026-12-18', '09:30:00', '12:30:00', 'Room 102', 'DOM Events & Async/Await',       'lecture',    'completed'),
    (5, 5, 1, '2026-12-19', '10:00:00', '13:00:00', 'Lab B',    'Express Middleware & Routing',   'workshop',   'completed'),
    (2, 4, 2, '2026-12-20', '14:00:00', '16:00:00', 'Room 102', 'JavaScript Unit Assessment',     'assessment', 'completed'),
    (5, 5, 1, '2026-12-21', '09:30:00', '12:30:00', 'Lab B',    'JWT Authentication & RBAC',      'lab',        'scheduled'),
    (6, 3, 1, '2026-12-21', '14:00:00', '16:00:00', 'Room 201', 'React Hooks & Protected Routes', 'lecture',    'scheduled'),
    (3, 4, 2, '2026-12-22', '09:00:00', '12:00:00', 'Room 101', 'ER Modeling & Normalization',    'lecture',    'cancelled');

-- 5. TEACHING LOGS (IDs 1–5)

INSERT INTO teaching_logs
    (schedule_id, actual_staff_id, actual_start_time, actual_end_time, hours_completed, attendance_count, topics_covered, remarks, status, submitted_at, reviewed_by, review_remarks, reviewed_at)
VALUES
    (1, 3, '2026-12-15 09:00:00', '2026-12-15 12:00:00', 3.00, 58, 'Lambda syntax, functional interfaces, Stream filter/map/reduce.',      'Good participation; shared practice sheet.',        'approved', '2026-12-15 12:30:00', 1,    'Well documented and on schedule.',                        '2026-12-15 17:30:00'),
    (2, 3, '2026-12-15 13:00:00', '2026-12-15 16:15:00', 3.25, 56, 'ArrayList vs LinkedList, HashMap internals, Comparable/Comparator.',   'Extended 15 mins to finish doubt clearing.',        'approved', '2026-12-15 16:40:00', 2,    'Approved including 15 min extra lab time.',               '2026-12-16 10:15:00'),
    (3, 4, '2026-12-18 09:30:00', '2026-12-18 12:30:00', 3.00, 60, 'Event bubbling/delegation, Promises, async/await, Fetch API.',         'Covered all planned examples.',                     'pending',  '2026-12-18 13:00:00', NULL, NULL,                                                      NULL),
    (4, 3, '2026-12-19 10:00:00', '2026-12-19 13:00:00', 3.00, 42, 'Express Router, custom error-handling middleware.',                    'Covered as substitute for Vikram Patil.',           'rejected', '2026-12-19 13:30:00', 2,    'Please mention exact lab exercises completed & resubmit.', '2026-12-19 18:00:00'),
    (5, 4, '2026-12-20 14:00:00', '2026-12-20 15:45:00', 1.75, 59, 'Conducted 90-min MCQ + coding quiz on ES6 and DOM.',                   '1 student absent (medical leave).',                 'pending',  '2026-12-20 16:00:00', NULL, NULL,                                                      NULL);

SELECT * FROM courses;
SELECT * FROM modules;
SELECT * FROM schedules;
SELECT * FROM teaching_logs;
SELECT * FROM users;

