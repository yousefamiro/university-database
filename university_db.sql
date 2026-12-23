--------------------------------------------------------------------------------
-- University Database Project
-- Oracle SQL - run top to bottom in SQL*Plus, SQLcl or SQL Developer:
--
--     @university_db.sql
--
-- The script is re-runnable: it drops the tables first, recreates them with
-- named constraints, indexes the foreign keys, then loads the sample data.
--
--   1. Clean slate
--   2. Tables
--   3. Indexes on the foreign keys
--   4. Sample data
--------------------------------------------------------------------------------


-- 1. Clean slate ---------------------------------------------------------------
-- Dropping in a loop means the script runs whether or not the tables exist yet.
BEGIN
    FOR t IN (SELECT table_name
                FROM user_tables
               WHERE table_name IN ('ATTENDS', 'ENROLLS_IN', 'TEACHES', 'SECTION',
                                    'STUDENT_PHONE', 'INSTRUCTOR_PHONE', 'STUDENT',
                                    'INSTRUCTOR', 'COURSE', 'DEPARTMENT'))
    LOOP
        EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS';
    END LOOP;
END;
/


-- 2. Tables --------------------------------------------------------------------

CREATE TABLE Department (
    Department_ID NUMBER(3),
    Dept_Name     VARCHAR2(100) NOT NULL,
    CONSTRAINT pk_department      PRIMARY KEY (Department_ID),
    CONSTRAINT uq_department_name UNIQUE (Dept_Name)
);

CREATE TABLE Course (
    Course_ID     VARCHAR2(10),
    Course_Name   VARCHAR2(150) NOT NULL,
    Hours         NUMBER(2)     NOT NULL,
    Department_ID NUMBER(3),
    CONSTRAINT pk_course            PRIMARY KEY (Course_ID),
    CONSTRAINT ck_course_hours      CHECK (Hours BETWEEN 1 AND 6),
    -- no ON DELETE clause: a department that still owns courses cannot be deleted
    CONSTRAINT fk_course_department FOREIGN KEY (Department_ID)
        REFERENCES Department (Department_ID)
);

CREATE TABLE Instructor (
    Instructor_ID NUMBER(6),
    First_Name    VARCHAR2(50) NOT NULL,
    Last_Name     VARCHAR2(50) NOT NULL,
    Email         VARCHAR2(100),
    City          VARCHAR2(50),
    Street        VARCHAR2(50),
    CONSTRAINT pk_instructor      PRIMARY KEY (Instructor_ID),
    CONSTRAINT uq_instructor_email UNIQUE (Email)
);

CREATE TABLE Instructor_Phone (
    Instructor_ID NUMBER(6),
    Phone         VARCHAR2(15),
    CONSTRAINT pk_instructor_phone PRIMARY KEY (Instructor_ID, Phone),
    -- a phone number has no meaning without its instructor
    CONSTRAINT fk_instructor_phone FOREIGN KEY (Instructor_ID)
        REFERENCES Instructor (Instructor_ID) ON DELETE CASCADE
);

CREATE TABLE Student (
    Student_ID NUMBER(7),
    First_Name VARCHAR2(50) NOT NULL,
    Last_Name  VARCHAR2(50) NOT NULL,
    Email      VARCHAR2(100),
    Birth_Date DATE,
    Level      NUMBER(2),
    City       VARCHAR2(50),
    Street     VARCHAR2(50),
    CONSTRAINT pk_student      PRIMARY KEY (Student_ID),
    CONSTRAINT uq_student_email UNIQUE (Email),
    CONSTRAINT ck_student_level CHECK (Level BETWEEN 1 AND 4)
);

CREATE TABLE Student_Phone (
    Student_ID NUMBER(7),
    Phone      VARCHAR2(15),
    CONSTRAINT pk_student_phone PRIMARY KEY (Student_ID, Phone),
    -- a phone number has no meaning without its student
    CONSTRAINT fk_student_phone FOREIGN KEY (Student_ID)
        REFERENCES Student (Student_ID) ON DELETE CASCADE
);

CREATE TABLE Section (
    Section_ID    NUMBER(5),
    Section_Name  VARCHAR2(50),
    Day           VARCHAR2(3),
    Start_Time    VARCHAR2(5),
    End_Time      VARCHAR2(5),
    Hall          VARCHAR2(10),
    Course_ID     VARCHAR2(10) NOT NULL,
    Instructor_ID NUMBER(6),
    CONSTRAINT pk_section PRIMARY KEY (Section_ID),
    CONSTRAINT ck_section_day CHECK
        (Day IN ('SAT', 'SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI')),
    CONSTRAINT ck_section_start CHECK
        (REGEXP_LIKE (Start_Time, '^([01][0-9]|2[0-3]):[0-5][0-9]$')),
    CONSTRAINT ck_section_end CHECK
        (REGEXP_LIKE (End_Time, '^([01][0-9]|2[0-3]):[0-5][0-9]$')),
    CONSTRAINT ck_section_time_order CHECK (End_Time > Start_Time),
    -- a section belongs to its course: deleting the course deletes its sections
    CONSTRAINT fk_section_course FOREIGN KEY (Course_ID)
        REFERENCES Course (Course_ID) ON DELETE CASCADE,
    -- a section survives its teacher leaving; the slot is simply left unassigned
    CONSTRAINT fk_section_instructor FOREIGN KEY (Instructor_ID)
        REFERENCES Instructor (Instructor_ID) ON DELETE SET NULL
);

CREATE TABLE Teaches (
    Course_ID     VARCHAR2(10),
    Instructor_ID NUMBER(6),
    Role          VARCHAR2(50),
    Date_Assigned DATE,
    CONSTRAINT pk_teaches PRIMARY KEY (Course_ID, Instructor_ID),
    CONSTRAINT ck_teaches_role CHECK
        (Role IN ('Main Instructor', 'Assistant', 'Lecturer', 'Teaching Assistant')),
    -- a teaching assignment belongs to its course
    CONSTRAINT fk_teaches_course FOREIGN KEY (Course_ID)
        REFERENCES Course (Course_ID) ON DELETE CASCADE,
    -- the assignment record is meaningless without the named instructor
    CONSTRAINT fk_teaches_instructor FOREIGN KEY (Instructor_ID)
        REFERENCES Instructor (Instructor_ID)
);

CREATE TABLE ENROLLS_IN (
    Student_ID      NUMBER(7),
    Section_ID      NUMBER(5),
    Enrollment_Date DATE DEFAULT SYSDATE,
    Grade           VARCHAR2(3),
    CONSTRAINT pk_enrolls_in PRIMARY KEY (Student_ID, Section_ID),
    CONSTRAINT ck_enrolls_in_grade CHECK
        (Grade IN ('A+', 'A', 'A-', 'B+', 'B', 'B-', 'C+', 'C', 'C-',
                   'D+', 'D', 'D-', 'F')),
    -- an enrollment is the link itself: it goes when either side goes
    CONSTRAINT fk_enrolls_student FOREIGN KEY (Student_ID)
        REFERENCES Student (Student_ID) ON DELETE CASCADE,
    CONSTRAINT fk_enrolls_section FOREIGN KEY (Section_ID)
        REFERENCES Section (Section_ID) ON DELETE CASCADE
);

CREATE TABLE ATTENDS (
    Student_ID    NUMBER(7),
    Section_ID    NUMBER(5),
    Session_No    NUMBER(2),
    Date_Attended DATE,
    Status        VARCHAR2(10),
    CONSTRAINT pk_attends PRIMARY KEY (Student_ID, Section_ID, Session_No),
    CONSTRAINT ck_attends_session CHECK (Session_No > 0),
    CONSTRAINT ck_attends_status CHECK
        (Status IN ('Present', 'Absent', 'Excused')),
    -- an attendance row is the link itself: it goes when either side goes
    CONSTRAINT fk_attends_student FOREIGN KEY (Student_ID)
        REFERENCES Student (Student_ID) ON DELETE CASCADE,
    CONSTRAINT fk_attends_section FOREIGN KEY (Section_ID)
        REFERENCES Section (Section_ID) ON DELETE CASCADE
);


-- 3. Indexes on the foreign keys -----------------------------------------------
-- Oracle does not index a foreign key automatically, so every foreign key whose
-- column is not already the leading column of a primary key or unique key gets
-- its own index. The ones not listed here are covered by their primary key:
--   Instructor_Phone (Instructor_ID, ...), Student_Phone (Student_ID, ...),
--   Teaches (Course_ID, ...), ENROLLS_IN (Student_ID, ...),
--   ATTENDS (Student_ID, ...)

CREATE INDEX idx_course_department  ON Course (Department_ID);
CREATE INDEX idx_section_course     ON Section (Course_ID);
CREATE INDEX idx_section_instructor ON Section (Instructor_ID);
CREATE INDEX idx_teaches_instructor ON Teaches (Instructor_ID);
CREATE INDEX idx_enrolls_section    ON ENROLLS_IN (Section_ID);
CREATE INDEX idx_attends_section    ON ATTENDS (Section_ID);


-- 4. Sample data ---------------------------------------------------------------

INSERT INTO Department (Department_ID, Dept_Name)
VALUES (101, 'Computer Science');
INSERT INTO Department (Department_ID, Dept_Name)
VALUES (102, 'Information Systems');
INSERT INTO Department (Department_ID, Dept_Name)
VALUES (103, 'Software Engineering');

INSERT INTO Course (Course_ID, Course_Name, Hours, Department_ID)
VALUES ('CS101', 'Introduction to Programming', 3, 101);
INSERT INTO Course (Course_ID, Course_Name, Hours, Department_ID)
VALUES ('CS201', 'Data Structures', 4, 101);
INSERT INTO Course (Course_ID, Course_Name, Hours, Department_ID)
VALUES ('IS110', 'Business Information', 3, 102);

INSERT INTO Instructor (Instructor_ID, First_Name, Last_Name, Email, City, Street)
VALUES (500001, 'Ahmed', 'Saleh', 'ahmed.s@uni.edu', 'Cairo', 'Nasr City');
INSERT INTO Instructor (Instructor_ID, First_Name, Last_Name, Email, City, Street)
VALUES (500002, 'Mona', 'Khaled', 'mona.k@uni.edu', 'Giza', 'Dokki');
INSERT INTO Instructor (Instructor_ID, First_Name, Last_Name, Email, City, Street)
VALUES (500003, 'Hany', 'Adel', 'hany.a@uni.edu', 'Alex', 'Stanley');

INSERT INTO Instructor_Phone (Instructor_ID, Phone) VALUES (500001, '0100001111');
INSERT INTO Instructor_Phone (Instructor_ID, Phone) VALUES (500002, '0100002222');
INSERT INTO Instructor_Phone (Instructor_ID, Phone) VALUES (500003, '0100003333');

INSERT INTO Student (Student_ID, First_Name, Last_Name, Email, Birth_Date, Level, City, Street)
VALUES (7000001, 'Youssef', 'Mohamed', 'youssef.m@uni.edu', DATE '2003-10-10', 2, 'Cairo', 'Heliopolis');
INSERT INTO Student (Student_ID, First_Name, Last_Name, Email, Birth_Date, Level, City, Street)
VALUES (7000002, 'Ali', 'Hassan', 'ali.h@uni.edu', DATE '2004-03-21', 1, 'Giza', 'Haram');
INSERT INTO Student (Student_ID, First_Name, Last_Name, Email, Birth_Date, Level, City, Street)
VALUES (7000003, 'Salma', 'Tarek', 'salma.t@uni.edu', DATE '2003-07-15', 3, 'Alex', 'Miami');

INSERT INTO Student_Phone (Student_ID, Phone) VALUES (7000001, '0123456789');
INSERT INTO Student_Phone (Student_ID, Phone) VALUES (7000002, '0112345678');
INSERT INTO Student_Phone (Student_ID, Phone) VALUES (7000003, '0109876543');

INSERT INTO Section (Section_ID, Section_Name, Day, Start_Time, End_Time, Hall, Course_ID, Instructor_ID)
VALUES (20001, 'Sec A', 'SAT', '10:00', '11:30', 'H1', 'CS101', 500001);
INSERT INTO Section (Section_ID, Section_Name, Day, Start_Time, End_Time, Hall, Course_ID, Instructor_ID)
VALUES (20002, 'Sec B', 'SUN', '12:00', '13:30', 'H2', 'CS201', 500002);
INSERT INTO Section (Section_ID, Section_Name, Day, Start_Time, End_Time, Hall, Course_ID, Instructor_ID)
VALUES (20003, 'Sec C', 'MON', '14:00', '15:30', 'H3', 'IS110', 500003);

INSERT INTO Teaches (Course_ID, Instructor_ID, Role, Date_Assigned)
VALUES ('CS101', 500001, 'Main Instructor', DATE '2024-02-01');
INSERT INTO Teaches (Course_ID, Instructor_ID, Role, Date_Assigned)
VALUES ('CS201', 500002, 'Assistant', DATE '2024-02-05');
INSERT INTO Teaches (Course_ID, Instructor_ID, Role, Date_Assigned)
VALUES ('IS110', 500003, 'Main Instructor', DATE '2024-02-10');

INSERT INTO ENROLLS_IN (Student_ID, Section_ID, Enrollment_Date, Grade)
VALUES (7000001, 20001, DATE '2024-02-12', 'A');
INSERT INTO ENROLLS_IN (Student_ID, Section_ID, Enrollment_Date, Grade)
VALUES (7000002, 20002, DATE '2024-02-13', 'B');
INSERT INTO ENROLLS_IN (Student_ID, Section_ID, Enrollment_Date, Grade)
VALUES (7000003, 20003, DATE '2024-02-14', 'A');

INSERT INTO ATTENDS (Student_ID, Section_ID, Session_No, Date_Attended, Status)
VALUES (7000001, 20001, 1, DATE '2024-03-01', 'Present');
INSERT INTO ATTENDS (Student_ID, Section_ID, Session_No, Date_Attended, Status)
VALUES (7000002, 20002, 1, DATE '2024-03-01', 'Absent');
INSERT INTO ATTENDS (Student_ID, Section_ID, Session_No, Date_Attended, Status)
VALUES (7000003, 20003, 1, DATE '2024-03-01', 'Excused');

COMMIT;
