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