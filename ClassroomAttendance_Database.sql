
USE ClassroomAttendance_Database;

-- 1
CREATE TABLE departments (
  department_id INT AUTO_INCREMENT PRIMARY KEY,
  department_code VARCHAR(10) NOT NULL UNIQUE,
  department_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

-- 2
CREATE TABLE programs (
  program_id INT AUTO_INCREMENT PRIMARY KEY,
  department_id INT NOT NULL,
  program_code VARCHAR(10) NOT NULL UNIQUE,
  program_name VARCHAR(120) NOT NULL,
  FOREIGN KEY (department_id) REFERENCES departments(department_id)
) ENGINE=InnoDB;

-- 3
CREATE TABLE teachers (
  teacher_id INT AUTO_INCREMENT PRIMARY KEY,
  department_id INT NOT NULL,
  first_name VARCHAR(50) NOT NULL,
  last_name VARCHAR(50) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE,
  phone VARCHAR(20),
  FOREIGN KEY (department_id) REFERENCES departments(department_id)
) ENGINE=InnoDB;

-- 4
CREATE TABLE students (
  student_id INT AUTO_INCREMENT PRIMARY KEY,
  student_number VARCHAR(20) NOT NULL UNIQUE,
  program_id INT NOT NULL,
  first_name VARCHAR(50) NOT NULL,
  last_name VARCHAR(50) NOT NULL,
  gender ENUM('Male','Female') NOT NULL,
  year_level TINYINT NOT NULL,
  email VARCHAR(100) UNIQUE,
  phone VARCHAR(20),
  CONSTRAINT chk_year_level CHECK (year_level BETWEEN 1 AND 6),
  FOREIGN KEY (program_id) REFERENCES programs(program_id)
) ENGINE=InnoDB;

-- 5
CREATE TABLE rooms (
  room_id INT AUTO_INCREMENT PRIMARY KEY,
  room_name VARCHAR(30) NOT NULL UNIQUE,
  building VARCHAR(50) NOT NULL,
  capacity INT NOT NULL,
  CONSTRAINT chk_room_capacity CHECK (capacity > 0)
) ENGINE=InnoDB;

-- 6
CREATE TABLE subjects (
  subject_id INT AUTO_INCREMENT PRIMARY KEY,
  subject_code VARCHAR(15) NOT NULL UNIQUE,
  subject_name VARCHAR(120) NOT NULL,
  units TINYINT NOT NULL,
  CONSTRAINT chk_units CHECK (units > 0)
) ENGINE=InnoDB;

-- 7
CREATE TABLE academic_terms (
  term_id INT AUTO_INCREMENT PRIMARY KEY,
  school_year VARCHAR(9) NOT NULL,
  semester ENUM('1st','2nd','Summer') NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  is_current BOOLEAN NOT NULL DEFAULT FALSE,
  UNIQUE KEY uq_term (school_year, semester),
  CONSTRAINT chk_term_dates CHECK (end_date > start_date)
) ENGINE=InnoDB;

-- 8
CREATE TABLE sections (
  section_id INT AUTO_INCREMENT PRIMARY KEY,
  subject_id INT NOT NULL,
  teacher_id INT NOT NULL,
  term_id INT NOT NULL,
  room_id INT NOT NULL,
  section_code VARCHAR(20) NOT NULL,
  UNIQUE KEY uq_section_code (section_code, term_id),
  FOREIGN KEY (subject_id) REFERENCES subjects(subject_id),
  FOREIGN KEY (teacher_id) REFERENCES teachers(teacher_id),
  FOREIGN KEY (term_id) REFERENCES academic_terms(term_id),
  FOREIGN KEY (room_id) REFERENCES rooms(room_id)
) ENGINE=InnoDB;

-- 9
CREATE TABLE enrollments (
  enrollment_id INT AUTO_INCREMENT PRIMARY KEY,
  student_id INT NOT NULL,
  section_id INT NOT NULL,
  date_enrolled DATE NOT NULL,
  UNIQUE KEY uq_enrollment (student_id, section_id),
  FOREIGN KEY (student_id) REFERENCES students(student_id),
  FOREIGN KEY (section_id) REFERENCES sections(section_id)
) ENGINE=InnoDB;

-- 10
CREATE TABLE schedules (
  schedule_id INT AUTO_INCREMENT PRIMARY KEY,
  section_id INT NOT NULL,
  day_of_week ENUM('Mon','Tue','Wed','Thu','Fri','Sat') NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  CONSTRAINT chk_schedule_time CHECK (end_time > start_time),
  FOREIGN KEY (section_id) REFERENCES sections(section_id)
) ENGINE=InnoDB;

-- 11
CREATE TABLE class_sessions (
  session_id INT AUTO_INCREMENT PRIMARY KEY,
  section_id INT NOT NULL,
  session_date DATE NOT NULL,
  topic VARCHAR(150),
  UNIQUE KEY uq_session (section_id, session_date),
  FOREIGN KEY (section_id) REFERENCES sections(section_id)
) ENGINE=InnoDB;

-- 12
CREATE TABLE attendance_status (
  status_id INT AUTO_INCREMENT PRIMARY KEY,
  status_name VARCHAR(20) NOT NULL UNIQUE,
  description VARCHAR(100)
) ENGINE=InnoDB;

-- 13
CREATE TABLE attendance (
  attendance_id INT AUTO_INCREMENT PRIMARY KEY,
  session_id INT NOT NULL,
  student_id INT NOT NULL,
  status_id INT NOT NULL,
  time_in TIME NULL,
  remarks VARCHAR(150),
  UNIQUE KEY uq_attendance (session_id, student_id),
  INDEX idx_attendance_student (student_id),
  FOREIGN KEY (session_id) REFERENCES class_sessions(session_id),
  FOREIGN KEY (student_id) REFERENCES students(student_id),
  FOREIGN KEY (status_id) REFERENCES attendance_status(status_id)
) ENGINE=InnoDB;

-- 14
CREATE TABLE excuse_requests (
  request_id INT AUTO_INCREMENT PRIMARY KEY,
  attendance_id INT NOT NULL UNIQUE,
  student_id INT NOT NULL,
  reason VARCHAR(255) NOT NULL,
  date_filed DATE NOT NULL,
  request_status ENUM('Pending','Approved','Rejected') NOT NULL DEFAULT 'Pending',
  reviewed_by INT NULL,
  FOREIGN KEY (attendance_id) REFERENCES attendance(attendance_id),
  FOREIGN KEY (student_id) REFERENCES students(student_id),
  FOREIGN KEY (reviewed_by) REFERENCES teachers(teacher_id)
) ENGINE=InnoDB;

-- 15
CREATE TABLE holidays (
  holiday_id INT AUTO_INCREMENT PRIMARY KEY,
  holiday_date DATE NOT NULL UNIQUE,
  holiday_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

-- 16
CREATE TABLE users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('Admin','Teacher','Student') NOT NULL,
  teacher_id INT NULL UNIQUE,
  student_id INT NULL UNIQUE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  -- a user must be linked to the right kind of record for their role
  CONSTRAINT chk_user_role_link CHECK (
       (role = 'Admin'   AND teacher_id IS NULL     AND student_id IS NULL)
    OR (role = 'Teacher' AND teacher_id IS NOT NULL AND student_id IS NULL)
    OR (role = 'Student' AND student_id IS NOT NULL AND teacher_id IS NULL)
  ),
  FOREIGN KEY (teacher_id) REFERENCES teachers(teacher_id),
  FOREIGN KEY (student_id) REFERENCES students(student_id)
) ENGINE=InnoDB;

-- 17
CREATE TABLE notifications (
  notification_id INT AUTO_INCREMENT PRIMARY KEY,
  student_id INT NOT NULL,
  message VARCHAR(255) NOT NULL,
  date_sent DATETIME NOT NULL,
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  FOREIGN KEY (student_id) REFERENCES students(student_id)
) ENGINE=InnoDB;

-- 18
CREATE TABLE attendance_logs (
  log_id INT AUTO_INCREMENT PRIMARY KEY,
  attendance_id INT NOT NULL,
  changed_by INT NOT NULL,
  old_status_id INT NULL,
  new_status_id INT NOT NULL,
  changed_at DATETIME NOT NULL,
  FOREIGN KEY (attendance_id) REFERENCES attendance(attendance_id),
  FOREIGN KEY (changed_by) REFERENCES users(user_id),
  FOREIGN KEY (old_status_id) REFERENCES attendance_status(status_id),
  FOREIGN KEY (new_status_id) REFERENCES attendance_status(status_id)
) ENGINE=InnoDB;

-- ---------------------- DATA ----------------------

INSERT INTO departments (department_id, department_code, department_name) VALUES
(1,'CCS','College of Computer Studies'),
(2,'CBA','College of Business Administration'),
(3,'CTE','College of Teacher Education'),
(4,'CAS','College of Arts and Sciences');

INSERT INTO programs (program_id, department_id, program_code, program_name) VALUES
(1,1,'BSIT','Bachelor of Science in Information Technology'),
(2,1,'BSCS','Bachelor of Science in Computer Science'),
(3,2,'BSBA','Bachelor of Science in Business Administration'),
(4,3,'BSED','Bachelor of Secondary Education'),
(5,4,'BSPSY','Bachelor of Science in Psychology');

INSERT INTO teachers (teacher_id, department_id, first_name, last_name, email, phone) VALUES
(1,1,'Maria','Santos','msantos@school.edu','09171110001'),
(2,1,'Jose','Reyes','jreyes@school.edu','09171110002'),
(3,2,'Ana','Cruz','acruz@school.edu','09171110003'),
(4,3,'Pedro','Garcia','pgarcia@school.edu','09171110004'),
(5,4,'Luz','Mendoza','lmendoza@school.edu','09171110005');

INSERT INTO students (student_id, student_number, program_id, first_name, last_name, gender, year_level, email, phone) VALUES
(1,'2026-0001',1,'Juan','Dela Cruz','Male',2,'juan.delacruz@student.edu','09281230001'),
(2,'2026-0002',1,'Maria','Lopez','Female',2,'maria.lopez@student.edu','09281230002'),
(3,'2026-0003',1,'Mark','Villanueva','Male',2,'mark.villanueva@student.edu','09281230003'),
(4,'2026-0004',2,'Angela','Ramos','Female',2,'angela.ramos@student.edu','09281230004'),
(5,'2026-0005',2,'Carlo','Bautista','Male',2,'carlo.bautista@student.edu','09281230005'),
(6,'2026-0006',3,'Sofia','Aquino','Female',1,'sofia.aquino@student.edu','09281230006'),
(7,'2026-0007',3,'Miguel','Torres','Male',1,'miguel.torres@student.edu','09281230007'),
(8,'2026-0008',4,'Hannah','Flores','Female',3,'hannah.flores@student.edu','09281230008'),
(9,'2026-0009',5,'Paolo','Navarro','Male',3,'paolo.navarro@student.edu','09281230009'),
(10,'2026-0010',5,'Isabel','Castillo','Female',3,'isabel.castillo@student.edu','09281230010');

INSERT INTO rooms (room_id, room_name, building, capacity) VALUES
(1,'CL-101','Computer Lab Building',40),
(2,'CL-102','Computer Lab Building',40),
(3,'RM-201','Main Building',50),
(4,'RM-202','Main Building',50),
(5,'AV-301','Annex Building',80);

INSERT INTO subjects (subject_id, subject_code, subject_name, units) VALUES
(1,'IT101','Introduction to Computing',3),
(2,'IT201','Database Management Systems',3),
(3,'CS202','Data Structures and Algorithms',3),
(4,'BA101','Principles of Management',3),
(5,'ED301','Facilitating Learning',3),
(6,'PSY101','General Psychology',3);

INSERT INTO academic_terms (term_id, school_year, semester, start_date, end_date, is_current) VALUES
(1,'2025-2026','2nd','2026-01-12','2026-05-29',FALSE),
(2,'2026-2027','1st','2026-08-03','2026-12-18',TRUE);

INSERT INTO sections (section_id, subject_id, teacher_id, term_id, room_id, section_code) VALUES
(1,2,1,2,1,'IT201-A'),
(2,3,2,2,2,'CS202-A'),
(3,4,3,2,3,'BA101-A'),
(4,6,5,2,5,'PSY101-A'),
(5,5,4,2,4,'ED301-A'),
(6,1,1,2,1,'IT101-B');

INSERT INTO enrollments (enrollment_id, student_id, section_id, date_enrolled) VALUES
(1,1,1,'2026-08-03'),
(2,2,1,'2026-08-03'),
(3,3,1,'2026-08-03'),
(4,4,1,'2026-08-04'),
(5,5,1,'2026-08-04'),
(6,1,2,'2026-08-03'),
(7,2,2,'2026-08-03'),
(8,6,2,'2026-08-05'),
(9,7,2,'2026-08-05'),
(10,3,3,'2026-08-04'),
(11,4,3,'2026-08-04'),
(12,8,3,'2026-08-05'),
(13,5,4,'2026-08-05'),
(14,9,4,'2026-08-05'),
(15,10,4,'2026-08-06');

INSERT INTO schedules (schedule_id, section_id, day_of_week, start_time, end_time) VALUES
(1,1,'Mon','08:00:00','10:00:00'),
(2,2,'Tue','10:00:00','12:00:00'),
(3,3,'Wed','13:00:00','15:00:00'),
(4,4,'Thu','09:00:00','11:00:00'),
(5,5,'Fri','13:00:00','15:00:00'),
(6,6,'Sat','08:00:00','11:00:00');

-- Session 8 moved from 2026-08-31 (National Heroes Day) to 2026-09-07.
INSERT INTO class_sessions (session_id, section_id, session_date, topic) VALUES
(1,1,'2026-08-10','Introduction to Databases'),
(2,1,'2026-08-17','Entity Relationship Diagrams'),
(3,1,'2026-08-24','Normalization'),
(4,2,'2026-08-11','Arrays and Linked Lists'),
(5,2,'2026-08-18','Stacks and Queues'),
(6,3,'2026-08-12','Functions of Management'),
(7,4,'2026-08-13','History of Psychology'),
(8,1,'2026-09-07','SQL Basics');

INSERT INTO attendance_status (status_id, status_name, description) VALUES
(1,'Present','Student attended the whole class'),
(2,'Absent','Student did not attend'),
(3,'Late','Student arrived after the grace period'),
(4,'Excused','Absence approved by the teacher');

INSERT INTO attendance (attendance_id, session_id, student_id, status_id, time_in, remarks) VALUES
-- session 1 (IT201-A)
(1,1,1,1,'07:55:00',NULL),
(2,1,2,1,'07:58:00',NULL),
(3,1,3,3,'08:20:00','Arrived late'),
(4,1,4,1,'07:50:00',NULL),
(5,1,5,2,NULL,'No notice'),
-- session 2 (IT201-A)
(6,2,1,1,'07:57:00',NULL),
(7,2,2,4,NULL,'Medical appointment'),
(8,2,3,1,'07:59:00',NULL),
(9,2,4,1,'07:52:00',NULL),
(10,2,5,1,'08:01:00',NULL),
-- session 4 (CS202-A)
(11,4,1,1,'09:58:00',NULL),
(12,4,2,1,'09:55:00',NULL),
(13,4,6,1,'09:59:00',NULL),
(14,4,7,2,NULL,'No notice'),
-- session 5 (CS202-A)
(15,5,1,1,'09:56:00',NULL),
(16,5,2,3,'10:15:00','Traffic'),
(17,5,6,1,'09:57:00',NULL),
(18,5,7,1,'09:59:00',NULL),
-- session 6 (BA101-A)
(19,6,3,1,'12:55:00',NULL),
(20,6,4,1,'12:58:00',NULL),
(21,6,8,2,NULL,'No notice'),
-- session 7 (PSY101-A)
(22,7,5,1,'08:57:00',NULL),
(23,7,9,1,'08:59:00',NULL),
(24,7,10,4,NULL,'Family emergency');

INSERT INTO excuse_requests (request_id, attendance_id, student_id, reason, date_filed, request_status, reviewed_by) VALUES
(1,7,2,'Medical appointment (certificate attached)','2026-08-18','Approved',1),
(2,24,10,'Family emergency','2026-08-14','Approved',5),
(3,5,5,'Was sick with fever','2026-08-12','Pending',NULL);

INSERT INTO holidays (holiday_id, holiday_date, holiday_name) VALUES
(1,'2026-08-21','Ninoy Aquino Day'),
(2,'2026-08-31','National Heroes Day'),
(3,'2026-11-30','Bonifacio Day');

INSERT INTO users (user_id, username, password_hash, role, teacher_id, student_id) VALUES
(1,'admin','$2y$10$samplehashAdminxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx','Admin',NULL,NULL),
(2,'msantos','$2y$10$samplehashTeacher1xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx','Teacher',1,NULL),
(3,'jreyes','$2y$10$samplehashTeacher2xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx','Teacher',2,NULL),
(4,'lmendoza','$2y$10$samplehashTeacher5xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx','Teacher',5,NULL),
(5,'2026-0001','$2y$10$samplehashStudent1xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx','Student',NULL,1),
(6,'2026-0002','$2y$10$samplehashStudent2xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx','Student',NULL,2);

INSERT INTO notifications (notification_id, student_id, message, date_sent, is_read) VALUES
(1,5,'You were marked absent in IT201-A on 2026-08-10.','2026-08-10 12:00:00',TRUE),
(2,3,'You were marked late in IT201-A on 2026-08-10.','2026-08-10 12:00:00',FALSE),
(3,7,'You were marked absent in CS202-A on 2026-08-11.','2026-08-11 14:00:00',FALSE),
(4,2,'Your excuse request for 2026-08-17 was approved.','2026-08-18 09:30:00',TRUE);

INSERT INTO attendance_logs (log_id, attendance_id, changed_by, old_status_id, new_status_id, changed_at) VALUES
(1,7,2,2,4,'2026-08-18 09:25:00'),
(2,24,4,2,4,'2026-08-14 10:00:00'),
(3,16,3,2,3,'2026-08-18 12:10:00');

-- ---------------------- QUICK CHECK ----------------------

SELECT 'tables' AS item, COUNT(*) AS total
  FROM information_schema.tables
 WHERE table_schema = DATABASE()
UNION ALL SELECT 'attendance rows', COUNT(*) FROM attendance
UNION ALL SELECT 'sections', COUNT(*) FROM sections
UNION ALL SELECT 'sessions on a holiday', COUNT(*)
  FROM class_sessions cs JOIN holidays h ON h.holiday_date = cs.session_date;