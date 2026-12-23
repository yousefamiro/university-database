# University Database

![ER diagram](er_diagram.png)


A database project for a university, written in Oracle SQL. The file `university_db.sql` creates ten tables that cover departments, courses, instructors, students, sections, who teaches what, who is enrolled where, and attendance. It then inserts a small set of sample rows so every table can be queried straight away.

The project is schema and data only: there are no views, no queries, no PL/SQL and no application code.

## What the script does

The file runs from top to bottom and does three things.

1. Creates ten tables with their columns, data types, primary keys, unique constraints, `CHECK` constraints and foreign keys.
2. Inserts the sample data: 3 departments, 3 courses, 3 instructors, 3 instructor phone numbers, 3 students, 3 student phone numbers, 3 sections, 3 teaching assignments, 3 enrollments and 3 attendance rows.
3. Runs `COMMIT` so the data is saved.

The first line is a comment, `-- University database project`. There are no `DROP TABLE` statements, so the script expects an empty schema and running it a second time in the same schema fails at the first `CREATE TABLE`.

## The tables

### Department

The departments of the university. Each department owns courses.

| Column | Type | Keys and constraints |
| --- | --- | --- |
| Department_ID | NUMBER(3) | primary key |
| Dept_Name | VARCHAR2(100) | not null, unique |

Nothing else references `Dept_Name`; it is only there to give the department a readable name. The unique constraint means two departments cannot have the same name.

### Course

A course offered by a department.

| Column | Type | Keys and constraints |
| --- | --- | --- |
| Course_ID | VARCHAR2(10) | primary key |
| Course_Name | VARCHAR2(150) | not null |
| Hours | NUMBER(2) | not null, `CHECK (Hours BETWEEN 1 AND 6)` |
| Department_ID | NUMBER(3) | foreign key to `Department(Department_ID)` |

The course id is text rather than a number, which is what allows ids like `CS101`. `Department_ID` is nullable, so a course can exist without a department, and there is no `ON DELETE` rule, so a department with courses cannot be deleted.

### Instructor

A member of teaching staff.

| Column | Type | Keys and constraints |
| --- | --- | --- |
| Instructor_ID | NUMBER(6) | primary key |
| First_Name | VARCHAR2(50) | not null |
| Last_Name | VARCHAR2(50) | not null |
| Email | VARCHAR2(100) | unique |
| City | VARCHAR2(50) | |
| Street | VARCHAR2(50) | |

`Email` is unique but nullable, so several instructors can have no email but no two can share one.

### Instructor_Phone

The phone numbers of an instructor. An instructor can have more than one, so this is a separate table.

| Column | Type | Keys and constraints |
| --- | --- | --- |
| Instructor_ID | NUMBER(6) | part of the primary key, foreign key to `Instructor(Instructor_ID)` `ON DELETE CASCADE` |
| Phone | VARCHAR2(15) | part of the primary key |

The primary key is the pair `(Instructor_ID, Phone)`, so the same number cannot be recorded twice for the same instructor, while the same number can belong to two different instructors. Deleting an instructor deletes their phone rows.

### Student

A student of the university.

| Column | Type | Keys and constraints |
| --- | --- | --- |
| Student_ID | NUMBER(7) | primary key |
| First_Name | VARCHAR2(50) | not null |
| Last_Name | VARCHAR2(50) | not null |
| Email | VARCHAR2(100) | unique |
| Birth_Date | DATE | |
| Level | NUMBER(2) | `CHECK (Level BETWEEN 1 AND 4)` |
| City | VARCHAR2(50) | |
| Street | VARCHAR2(50) | |

`Level` is the academic year, limited to 1 to 4. The address is stored as two plain text columns, city and street.

### Student_Phone

The phone numbers of a student, built the same way as `Instructor_Phone`.

| Column | Type | Keys and constraints |
| --- | --- | --- |
| Student_ID | NUMBER(7) | part of the primary key, foreign key to `Student(Student_ID)` `ON DELETE CASCADE` |
| Phone | VARCHAR2(15) | part of the primary key |

### Section

A section of a course: one group that meets on a given day, at a given time, in a given hall, taught by an instructor.

| Column | Type | Keys and constraints |
| --- | --- | --- |
| Section_ID | NUMBER(5) | primary key |
| Section_Name | VARCHAR2(50) | |
| Day | VARCHAR2(3) | `CHECK (Day IN ('SAT','SUN','MON','TUE','WED','THU','FRI'))` |
| Start_Time | VARCHAR2(5) | |
| End_Time | VARCHAR2(5) | |
| Hall | VARCHAR2(10) | |
| Course_ID | VARCHAR2(10) | not null, foreign key to `Course(Course_ID)` `ON DELETE CASCADE` |
| Instructor_ID | NUMBER(6) | foreign key to `Instructor(Instructor_ID)` `ON DELETE SET NULL` |

The day is a three-letter code. The times are text in 24-hour `HH:MI` form, and there is no check on their format, so any text up to five characters is accepted. Deleting the course deletes its sections; deleting the instructor leaves the section in place with no instructor.

### Teaches

Which instructor teaches which course, and in what role. This is the many-to-many table between `Course` and `Instructor`.

| Column | Type | Keys and constraints |
| --- | --- | --- |
| Course_ID | VARCHAR2(10) | part of the primary key, foreign key to `Course(Course_ID)` `ON DELETE CASCADE` |
| Instructor_ID | NUMBER(6) | part of the primary key, foreign key to `Instructor(Instructor_ID)` |
| Role | VARCHAR2(50) | `CHECK (Role IN ('Main Instructor','Assistant','Lecturer','Teaching Assistant'))` |
| Date_Assigned | DATE | |

The primary key is the pair `(Course_ID, Instructor_ID)`, so the same instructor cannot be assigned to the same course twice, but can be assigned to many courses. The instructor foreign key has no `ON DELETE` rule, so an instructor who still has a row here cannot be deleted.

### ENROLLS_IN

Which student is enrolled in which section, with the date and the final grade. This is the many-to-many table between `Student` and `Section`.

| Column | Type | Keys and constraints |
| --- | --- | --- |
| Student_ID | NUMBER(7) | part of the primary key, foreign key to `Student(Student_ID)` `ON DELETE CASCADE` |
| Section_ID | NUMBER(5) | part of the primary key, foreign key to `Section(Section_ID)` `ON DELETE CASCADE` |
| Enrollment_Date | DATE | default `SYSDATE` |
| Grade | VARCHAR2(3) | `CHECK (Grade IN ('A+','A','A-','B+','B','B-','C+','C','C-','D+','D','D-','F'))` |

The primary key is the pair `(Student_ID, Section_ID)`, so a student can enroll in a given section only once. `Enrollment_Date` fills itself with the current date when the column is left out of an insert. The grade is a text code from a fixed list, and it is nullable, so an enrollment can exist before a grade is given. Deleting either the student or the section deletes the enrollment.

### ATTENDS

Attendance records: for a student in a section, one row per session.

| Column | Type | Keys and constraints |
| --- | --- | --- |
| Student_ID | NUMBER(7) | part of the primary key, foreign key to `Student(Student_ID)` `ON DELETE CASCADE` |
| Section_ID | NUMBER(5) | part of the primary key, foreign key to `Section(Section_ID)` `ON DELETE CASCADE` |
| Session_No | NUMBER(2) | part of the primary key |
| Date_Attended | DATE | |
| Status | VARCHAR2(10) | `CHECK (Status IN ('Present','Absent','Excused'))` |

The primary key is `(Student_ID, Section_ID, Session_No)`, so a student has at most one attendance row per session number in a section. Sessions are identified by their number rather than by their date, which is why the same date can appear on many rows. `Date_Attended` is stored but not part of the key.

## How the tables relate

`Department` to `Course` is one to many, through `Course.Department_ID`. One department can own many courses; a course belongs to at most one department.

`Course` to `Section` is one to many, through `Section.Course_ID`. A course is taught in one or more sections.

`Instructor` to `Section` is one to many, through `Section.Instructor_ID`. This is the direct link that says who teaches a particular section, and it can be empty.

`Course` and `Instructor` are also linked many to many through `Teaches`, which carries the role and the assignment date.

`Student` and `Section` are linked many to many through `ENROLLS_IN`, which carries the enrollment date and the grade.

`ATTENDS` sits under `ENROLLS_IN`: it uses the same `(Student_ID, Section_ID)` pair plus a session number, so attendance only makes sense for a student who is enrolled in that section. There is no foreign key enforcing that, however, because the pair points at `Student` and `Section` separately rather than at the `ENROLLS_IN` row.

`Instructor_Phone` and `Student_Phone` are one-to-many children of `Instructor` and `Student`.

Deletes cascade in one direction: deleting a student removes their phone numbers, enrollments and attendance; deleting a section removes its enrollments and attendance; deleting a course removes its sections, and those sections take their enrollments and attendance with them; deleting an instructor removes their phone numbers and sets the instructor of their sections to null.

## The sample data

Three departments: 101 Computer Science, 102 Information Systems, 103 Software Engineering.

Three courses: `CS101` Introduction to Programming, 3 hours, department 101; `CS201` Data Structures, 4 hours, department 101; `IS110` Business Information, 3 hours, department 102.

Three instructors: 500001 Ahmed Saleh, Cairo, Nasr City; 500002 Mona Khaled, Giza, Dokki; 500003 Hany Adel, Alex, Stanley. Each has one email at `uni.edu` and one phone number.

Three students: 7000001 Youssef Mohamed, born 2003-10-10, level 2, Cairo, Heliopolis; 7000002 Ali Hassan, born 2004-03-21, level 1, Giza, Haram; 7000003 Salma Tarek, born 2003-07-15, level 3, Alex, Miami. Each has one phone number.

Three sections: 20001 Sec A, Saturday 10:00 to 11:30, hall H1, course `CS101`, instructor 500001; 20002 Sec B, Sunday 12:00 to 13:30, hall H2, course `CS201`, instructor 500002; 20003 Sec C, Monday 14:00 to 15:30, hall H3, course `IS110`, instructor 500003.

Three teaching assignments: 500001 as Main Instructor on `CS101`, 500002 as Assistant on `CS201`, 500003 as Main Instructor on `IS110`, with assignment dates in February 2024.

Three enrollments: student 7000001 in section 20001 with grade A, student 7000002 in section 20002 with grade B, student 7000003 in section 20003 with grade A, all enrolled in February 2024.

Three attendance rows: session 1 on 2024-03-01 for each of the three enrollments, marked Present, Absent and Excused.

Every foreign key in the sample data points at a row that exists, and every `CHECK` constraint is satisfied, so the whole file runs without an error on an empty schema.

## How to run it

You need Oracle Database and a client to run the script, either SQL*Plus, SQLcl or SQL Developer. The script uses `VARCHAR2`, `NUMBER` and `DATE` and the `SYSDATE` default, so it is Oracle syntax and will not run unchanged on MySQL, SQL Server or PostgreSQL.

In SQL*Plus or SQLcl, from the folder that holds the file:

```
@university_db.sql
```

In SQL Developer, open `university_db.sql` and run it as a script.

Run it in an empty schema, or on a fresh user. Because there are no `DROP TABLE` statements at the top, a second run fails on the first `CREATE TABLE` with `ORA-00955: name is already used by an existing object`.

## The ER diagram

`er_diagram.png` in this repository shows the same ten tables as boxes, with their columns, the primary and foreign keys marked, and the relationships drawn between them. It is a picture of this schema, not something the script generates.

## Known limitations

- No `DROP TABLE` statements. The script only runs cleanly on an empty schema, and running it twice fails at the first `CREATE TABLE`.
- No sequences or identity columns. Every id in the sample data is typed by hand, and an application using these tables would have to produce the next id itself.
- `Start_Time` and `End_Time` are `VARCHAR2(5)` with no format check, so `9:00`, `10:00` and `abc` are all accepted. Any comparison between them is a text comparison, which only sorts correctly while every value is `HH:MI` with two-digit hours.
- `Day` is a three-letter code with no link to a real date. A section is a weekly slot, not a dated event.
- `ATTENDS` keys on `Session_No` rather than on the date, so there is no way to record two sessions of the same section on the same day without inventing session numbers.
- `ATTENDS` does not reference `ENROLLS_IN`, so nothing in the database stops an attendance row for a student who never enrolled in that section.
- Only primary keys and unique constraints are indexed. The foreign keys are not indexed, which on a real data volume makes the joins and the cascade deletes slower.
- Deleting an instructor fails if the instructor still has a row in `Teaches`, because that foreign key has no `ON DELETE` rule, even though `Section.Instructor_ID` would be set to null.
- Grades are stored as text from a fixed list, so they cannot be averaged or sorted numerically without converting them.
- There are no views, no queries, no triggers and no stored procedures in the project. The file creates and fills the tables and stops there.
- The sample data is small on purpose: three rows in most tables, and one attendance session per student.
