-- =====================================================================
-- Student Course Selection Management System (SCMS)
-- Course project for "Database Fundamentals & Systems"
-- Target DBMS : MySQL 8.0+
-- Contents    : schema definition, constraints, indexes, sample data,
--               representative queries, and a data generator used for
--               the performance analysis in the course report.
-- =====================================================================

DROP DATABASE IF EXISTS scms;
CREATE DATABASE scms
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_general_ci;
  USE scms;
  
-- ---------------------------------------------------------------------
-- 1. Table definitions (3NF)
-- ---------------------------------------------------------------------

CREATE TABLE department (
    dept_id         INT AUTO_INCREMENT PRIMARY KEY COMMENT 'department id',
    dept_name       VARCHAR(50)  NOT NULL UNIQUE   COMMENT 'department name',
    office_location VARCHAR(100) NULL              COMMENT 'office location',
    phone           VARCHAR(20)  NULL              COMMENT 'contact phone'
) ENGINE = InnoDB COMMENT = 'departments/schools of the university';

CREATE TABLE student (
    student_id   INT AUTO_INCREMENT PRIMARY KEY COMMENT 'student id',
    student_no   CHAR(12)    NOT NULL UNIQUE    COMMENT 'student number',
    name         VARCHAR(30) NOT NULL           COMMENT 'student name',
    gender       ENUM('M','F') NOT NULL DEFAULT 'M',
    birth_date   DATE        NULL,
    dept_id      INT         NOT NULL,
    enroll_year  YEAR        NOT NULL,
    CONSTRAINT fk_student_dept FOREIGN KEY (dept_id)
        REFERENCES department (dept_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB COMMENT = 'students';

CREATE TABLE teacher (
    teacher_id INT AUTO_INCREMENT PRIMARY KEY,
    name       VARCHAR(30) NOT NULL,
    title      VARCHAR(20) NULL COMMENT 'professor / associate / lecturer',
    dept_id    INT         NOT NULL,
    CONSTRAINT fk_teacher_dept FOREIGN KEY (dept_id)
        REFERENCES department (dept_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB COMMENT = 'teachers';

CREATE TABLE course (
    course_id   INT AUTO_INCREMENT PRIMARY KEY,
    course_no   CHAR(8)     NOT NULL UNIQUE,
    course_name VARCHAR(60) NOT NULL,
    credit      DECIMAL(3,1) NOT NULL CHECK (credit BETWEEN 0.5 AND 10),
    teacher_id  INT         NOT NULL,
    capacity    INT         NOT NULL DEFAULT 120 CHECK (capacity > 0),
    CONSTRAINT fk_course_teacher FOREIGN KEY (teacher_id)
        REFERENCES teacher (teacher_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB COMMENT = 'courses offered each semester';

CREATE TABLE enrollment (
    enroll_id  BIGINT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id  INT NOT NULL,
    semester   CHAR(5) NOT NULL COMMENT 'e.g. 2025A = autumn 2025',
    score      DECIMAL(5,1) NULL CHECK (score BETWEEN 0 AND 100),
    CONSTRAINT uk_enroll UNIQUE (student_id, course_id, semester),
    CONSTRAINT fk_enroll_student FOREIGN KEY (student_id)
        REFERENCES student (student_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_enroll_course FOREIGN KEY (course_id)
        REFERENCES course (course_id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE = InnoDB COMMENT = 'associative entity for the M:N selects relationship';

-- ---------------------------------------------------------------------
-- 2. Secondary indexes (used by the performance experiments)
-- ---------------------------------------------------------------------

CREATE INDEX idx_student_name    ON student (name);
CREATE INDEX idx_student_dept    ON student (dept_id);
CREATE INDEX idx_course_name     ON course (course_name);
CREATE INDEX idx_enroll_course   ON enrollment (course_id);
CREATE INDEX idx_enroll_semester ON enrollment (semester, score);

-- ---------------------------------------------------------------------
-- 3. Sample data
-- ---------------------------------------------------------------------

INSERT INTO department (dept_name, office_location, phone) VALUES
('School of Computer Science', 'Lanjiang Building A301', '025-58000001'),
('School of Atmospheric Sciences', 'Yuejiang Building 210',  '025-58000002'),
('School of Electronic Engineering', 'Binjiang Building B405',  '025-58000003'),
('School of Management', 'Linjiang Building 118',            '025-58000004');

INSERT INTO teacher (name, title, dept_id) VALUES
('Prof. Zhang Guoqiang', 'Professor',           1),
('Dr. Liu Jingyi',       'Associate Professor', 1),
('Ms. Huang Xin',        'Lecturer',            1),
('Prof. Wu Hailong',     'Professor',           2),
('Dr. Zheng Yue',        'Associate Professor', 3),
('Ms. Qian Ruoyu',       'Lecturer',            4);

INSERT INTO course (course_no, course_name, credit, teacher_id, capacity) VALUES
('CS200101', 'Database Fundamentals & Systems', 4.0, 1, 120),
('CS200102', 'Data Structures and Algorithms',  3.5, 2, 150),
('CS200103', 'Operating Systems',               4.0, 3, 100),
('AT100201', 'Meteorological Statistics',       3.0, 4, 100),
('EE300105', 'Signals and Systems',             3.5, 5, 130),
('MG400110', 'Management Information Systems',  2.5, 6, 140);

-- students 1 and 2 are the two members of our project team
INSERT INTO student (student_no, name, gender, birth_date, dept_id, enroll_year) VALUES
('202453080107', 'Nakalonge Henry Daniel',    'M', '2005-03-12', 1, 2024),
('202453080105', 'Abdullah Hamas Fahmi',  'M', '2004-11-02', 1, 2024),
('202453080111', 'Keziah',  'F', '2005-06-25', 1, 2023),
('202212200004', 'Rex Chisha',   'M', '2004-01-19', 2, 2022),
('202212200005', 'Joy Banda',    'F', '2005-09-08', 2, 2022),
('202312200006', 'Yang Haoran',  'M', '2005-05-30', 3, 2023),
('202412200007', 'Zhao Mengqi',  'F', '2006-02-14', 3, 2024),
('202412200008', 'Sun Junjie',   'M', '2005-12-01', 4, 2024),
('202312200009', 'Zhou Xinyi',   'F', '2005-07-22', 4, 2023),
('202212200010', 'Wu Kexin',     'F', '2004-04-17', 1, 2022);

-- score = NULL means the course is taken this semester but not graded yet
INSERT INTO enrollment (student_id, course_id, semester, score) VALUES
(1, 1, '2025A', 88.0), (1, 2, '2025A', 91.5), (1, 3, '2024A', 76.0), (1, 4, '2024A', 83.5),
(2, 1, '2025A', 72.5), (2, 2, '2025A', 85.0), (2, 3, '2025A', NULL),
(3, 1, '2025A', 94.0), (3, 5, '2025A', 81.0),
(4, 4, '2025A', 67.5), (4, 6, '2024A', 79.0),
(5, 4, '2025A', 88.5), (5, 6, '2025A', NULL),
(6, 5, '2025A', 73.0), (6, 1, '2025A', 64.5),
(7, 5, '2025A', 90.5),
(8, 6, '2025A', 84.0),
(9, 6, '2025A', 77.5), (9, 2, '2024A', 92.0),
(10,1, '2025A', 89.0), (10,3, '2025A', 95.0);

-- ---------------------------------------------------------------------
-- 4. Representative queries of the application
-- ---------------------------------------------------------------------

-- Q1: find a student by exact name (uses idx_student_name)
SELECT student_no, name, dept_id FROM student WHERE name = 'Nakalonge Henry Daniel';

-- Q1b: the second team member's record
SELECT student_no, name, dept_id FROM student WHERE name = 'Abdullah Hamas Fahmi';

-- Q2: transcript of one student with course and teacher (multi-table join)
SELECT s.name  AS student_name,
       c.course_name,
       t.name  AS teacher_name,
       e.semester,
       e.score
FROM   enrollment e
JOIN   student s ON s.student_id = e.student_id
JOIN   course  c ON c.course_id  = e.course_id
JOIN   teacher t ON t.teacher_id = c.teacher_id
WHERE  e.student_id = 1; 

-- Q3: score distribution of one course in a semester (range filter)
SELECT c.course_name, e.semester,
       COUNT(*)                AS enrolled,
       AVG(e.score)            AS avg_score,
       MAX(e.score)            AS max_score,
       MIN(e.score)            AS min_score
FROM   enrollment e
JOIN   course c ON c.course_id = e.course_id
WHERE  e.semester = '2025A'
GROUP  BY c.course_name;  

-- Q4: top students by average score (aggregate + sort)
SELECT s.name, AVG(e.score) AS avg_score
FROM   enrollment e
JOIN   student s ON s.student_id = e.student_id
GROUP  BY s.student_id, s.name
ORDER  BY avg_score DESC
LIMIT  5;

-- ---------------------------------------------------------------------
-- 5. Bulk data generator for the performance experiments
--    Inserts 20,000 synthetic students + 50 synthetic courses, then
--    n enrollment rows with UNIQUE (student, course, semester) combos.
--    Run once to build the test dataset:   CALL gen_enrollment(100000);
-- ---------------------------------------------------------------------

DELIMITER //
CREATE PROCEDURE gen_enrollment(IN n INT)
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE j INT DEFAULT 0;
    DECLARE ns INT DEFAULT 20000;  -- synthetic students
    DECLARE nc INT DEFAULT 50;     -- synthetic courses

    START TRANSACTION;

    -- synthetic students (ids continue after the 10 sample students)
    WHILE i <= ns DO
        INSERT INTO student (student_no, name, gender, birth_date, dept_id, enroll_year)
        VALUES (CONCAT('2023', LPAD(100000 + i, 8, '0')),
                CONCAT('TestStudent', i),
                IF(i % 2 = 0, 'F', 'M'),
                '2004-01-01',
                1 + (i % 4),
                2023);
        SET i = i + 1;
    END WHILE;

    -- synthetic courses (ids continue after the 6 sample courses)
    SET i = 1;
    WHILE i <= nc DO
        INSERT INTO course (course_no, course_name, credit, teacher_id, capacity)
        VALUES (CONCAT('TS', LPAD(i, 6, '0')),
                CONCAT('Test Course ', i),
                3.0,
                1 + (i - 1) % 6,
                200);
        SET i = i + 1;
    END WHILE;

    -- enrollment rows: deterministic unique combos, scores random
    WHILE j < n DO
        INSERT INTO enrollment (student_id, course_id, semester, score)
        VALUES (11 + ((j DIV (4 * nc)) % ns),
                7 + ((j DIV 4) % nc),
                ELT(1 + (j % 4), '2024A', '2024S', '2025A', '2025S'),
                ROUND(50 + RAND() * 50, 1));
        SET j = j + 1;
    END WHILE;

    COMMIT;
END //
DELIMITER ;
USE scms;
CALL gen_enrollment(100000);

SELECT COUNT(*) AS total_students
FROM student;

SELECT COUNT(*) AS total_courses
FROM course;

USE scms;
EXPLAIN ANALYZE
SELECT *
FROM student
WHERE name = 'TestStudent1';

EXPLAIN ANALYZE
SELECT *
FROM student IGNORE INDEX (idx_student_name)
WHERE name = 'TestStudent1';

EXPLAIN ANALYZE
SELECT
    s.name AS student_name,
    c.course_name,
    t.name AS teacher_name,
    e.semester,
    e.score
FROM enrollment e
JOIN student s ON s.student_id = e.student_id
JOIN course c ON c.course_id = e.course_id
JOIN teacher t ON t.teacher_id = c.teacher_id
WHERE e.student_id = 1;

EXPLAIN ANALYZE
SELECT c.course_name, e.semester,
       COUNT(*) AS enrolled,
       AVG(e.score) AS avg_score,
       MAX(e.score) AS max_score,
       MIN(e.score) AS min_score
FROM enrollment e
JOIN course c ON c.course_id = e.course_id
WHERE e.semester = '2025A'
GROUP BY c.course_name;

EXPLAIN ANALYZE
SELECT s.name, AVG(e.score) AS avg_score
FROM enrollment e
JOIN student s ON s.student_id = e.student_id
GROUP BY s.student_id, s.name
ORDER BY avg_score DESC
LIMIT 5;

-- After generating, compare plans with:
--   EXPLAIN ANALYZE SELECT ... ;      -- with indexes
--   ALTER TABLE student DROP INDEX idx_student_name;  -- then re-test









  
  