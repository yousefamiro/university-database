-- University database project

CREATE TABLE Department (
    Department_ID NUMBER(3) PRIMARY KEY,
    Dept_Name VARCHAR2(100) NOT NULL UNIQUE
);

CREATE TABLE Course (
    Course_ID VARCHAR2(10) PRIMARY KEY,
    Course_Name VARCHAR2(150) NOT NULL,
    Hours NUMBER(2) NOT NULL CHECK (Hours BETWEEN 1 AND 6),
    Department_ID NUMBER(3),
    FOREIGN KEY (Department_ID) REFERENCES Department(Department_ID)
);

CREATE TABLE Instructor (
    Instructor_ID NUMBER(6) PRIMARY KEY,
    First_Name VARCHAR2(50) NOT NULL,
    Last_Name VARCHAR2(50) NOT NULL,
    Email VARCHAR2(100) UNIQUE,
    City VARCHAR2(50),
    Street VARCHAR2(50)
);

CREATE TABLE Instructor_Phone (
    Instructor_ID NUMBER(6),
    Phone VARCHAR2(15),
    PRIMARY KEY (Instructor_ID, Phone),
    FOREIGN KEY (Instructor_ID) REFERENCES Instructor(Instructor_ID) ON DELETE CASCADE
);

CREATE TABLE Student (
    Student_ID NUMBER(7) PRIMARY KEY,
    First_Name VARCHAR2(50) NOT NULL,
    Last_Name VARCHAR2(50) NOT NULL,
    Email VARCHAR2(100) UNIQUE,
    Birth_Date DATE,
    Level NUMBER(2) CHECK (Level BETWEEN 1 AND 4),
    City VARCHAR2(50),
    Street VARCHAR2(50)
);

CREATE TABLE Student_Phone (
    Student_ID NUMBER(7),
    Phone VARCHAR2(15),
    PRIMARY KEY (Student_ID, Phone),
    FOREIGN KEY (Student_ID) REFERENCES Student(Student_ID) ON DELETE CASCADE
);

CREATE TABLE Section (
    Section_ID NUMBER(5) PRIMARY KEY,
    Section_Name VARCHAR2(50),
    Day VARCHAR2(3) CHECK (Day IN ('SAT', 'SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI')),
    Start_Time VARCHAR2(5),
    End_Time VARCHAR2(5),
    Hall VARCHAR2(10),
    Course_ID VARCHAR2(10) NOT NULL,
    Instructor_ID NUMBER(6),
    FOREIGN KEY (Course_ID) REFERENCES Course(Course_ID) ON DELETE CASCADE,
    FOREIGN KEY (Instructor_ID) REFERENCES Instructor(Instructor_ID) ON DELETE SET NULL
);

CREATE TABLE Teaches (
    Course_ID VARCHAR2(10),
    Instructor_ID NUMBER(6),
    Role VARCHAR2(50) CHECK (Role IN ('Main Instructor', 'Assistant', 'Lecturer', 'Teaching Assistant')),
    Date_Assigned DATE,
    PRIMARY KEY (Course_ID, Instructor_ID),
    FOREIGN KEY (Course_ID) REFERENCES Course(Course_ID) ON DELETE CASCADE,
    FOREIGN KEY (Instructor_ID) REFERENCES Instructor(Instructor_ID)
);

CREATE TABLE ENROLLS_IN (
    Student_ID NUMBER(7),
    Section_ID NUMBER(5),
    Enrollment_Date DATE DEFAULT SYSDATE,
    Grade VARCHAR2(3) CHECK (Grade IN ('A+', 'A', 'A-', 'B+', 'B', 'B-', 'C+', 'C', 'C-', 'D+', 'D', 'D-', 'F')),
    PRIMARY KEY (Student_ID, Section_ID),
    FOREIGN KEY (Student_ID) REFERENCES Student(Student_ID) ON DELETE CASCADE,
    FOREIGN KEY (Section_ID) REFERENCES Section(Section_ID) ON DELETE CASCADE
);

CREATE TABLE ATTENDS (
    Student_ID NUMBER(7),
    Section_ID NUMBER(5),
    Session_No NUMBER(2),
    Date_Attended DATE,
    Status VARCHAR2(10) CHECK (Status IN ('Present', 'Absent', 'Excused')),
    PRIMARY KEY (Student_ID, Section_ID, Session_No),
    FOREIGN KEY (Student_ID) REFERENCES Student(Student_ID) ON DELETE CASCADE,
    FOREIGN KEY (Section_ID) REFERENCES Section(Section_ID) ON DELETE CASCADE
);

INSERT INTO Department VALUES (101, 'Computer Science');
INSERT INTO Department VALUES (102, 'Information Systems');
INSERT INTO Department VALUES (103, 'Software Engineering');

INSERT INTO Course VALUES ('CS101', 'Introduction to Programming', 3, 101);
INSERT INTO Course VALUES ('CS201', 'Data Structures', 4, 101);
INSERT INTO Course VALUES ('IS110', 'Business Information', 3, 102);

INSERT INTO Instructor VALUES (500001, 'Ahmed', 'Saleh', 'ahmed.s@uni.edu', 'Cairo', 'Nasr City');
INSERT INTO Instructor VALUES (500002, 'Mona', 'Khaled', 'mona.k@uni.edu', 'Giza', 'Dokki');
INSERT INTO Instructor VALUES (500003, 'Hany', 'Adel', 'hany.a@uni.edu', 'Alex', 'Stanley');

INSERT INTO Instructor_Phone VALUES (500001, '0100001111');
INSERT INTO Instructor_Phone VALUES (500002, '0100002222');
INSERT INTO Instructor_Phone VALUES (500003, '0100003333');

INSERT INTO Student VALUES (7000001, 'Youssef', 'Mohamed', 'youssef.m@uni.edu', DATE '2003-10-10', 2, 'Cairo', 'Heliopolis');
INSERT INTO Student VALUES (7000002, 'Ali', 'Hassan', 'ali.h@uni.edu', DATE '2004-03-21', 1, 'Giza', 'Haram');
INSERT INTO Student VALUES (7000003, 'Salma', 'Tarek', 'salma.t@uni.edu', DATE '2003-07-15', 3, 'Alex', 'Miami');

INSERT INTO Student_Phone VALUES (7000001, '0123456789');
INSERT INTO Student_Phone VALUES (7000002, '0112345678');
INSERT INTO Student_Phone VALUES (7000003, '0109876543');

INSERT INTO Section VALUES (20001, 'Sec A', 'SAT', '10:00', '11:30', 'H1', 'CS101', 500001);
INSERT INTO Section VALUES (20002, 'Sec B', 'SUN', '12:00', '13:30', 'H2', 'CS201', 500002);
INSERT INTO Section VALUES (20003, 'Sec C', 'MON', '14:00', '15:30', 'H3', 'IS110', 500003);

INSERT INTO Teaches VALUES ('CS101', 500001, 'Main Instructor', DATE '2024-02-01');
INSERT INTO Teaches VALUES ('CS201', 500002, 'Assistant', DATE '2024-02-05');
INSERT INTO Teaches VALUES ('IS110', 500003, 'Main Instructor', DATE '2024-02-10');

INSERT INTO ENROLLS_IN VALUES (7000001, 20001, DATE '2024-02-12', 'A');
INSERT INTO ENROLLS_IN VALUES (7000002, 20002, DATE '2024-02-13', 'B');
INSERT INTO ENROLLS_IN VALUES (7000003, 20003, DATE '2024-02-14', 'A');

INSERT INTO ATTENDS VALUES (7000001, 20001, 1, DATE '2024-03-01', 'Present');
INSERT INTO ATTENDS VALUES (7000002, 20002, 1, DATE '2024-03-01', 'Absent');
INSERT INTO ATTENDS VALUES (7000003, 20003, 1, DATE '2024-03-01', 'Excused');

COMMIT;
