# University Database

![ER diagram](er_diagram.png)

A database project for a university schema in Oracle SQL. It has ten tables covering departments, courses, instructors, students, sections, enrollment and attendance, and the script also inserts sample data so the tables can be queried straight away.

Tables:

- Department: departments and their names.
- Course: courses with their hours and the department they belong to.
- Instructor: instructors with email and address.
- Instructor_Phone: instructor phone numbers.
- Student: students with birth date, level and address.
- Student_Phone: student phone numbers.
- Section: a section of a course, with its day, start time, end time, hall and instructor.
- Teaches: which instructor teaches which course, and in what role.
- ENROLLS_IN: which student is enrolled in which section, with the date and grade.
- ATTENDS: attendance for a student in a section, with the session number, date and status.

To run it, open the script in SQL*Plus or SQL Developer and run it:

```
@university_db.sql
```

It needs Oracle 11g or later.
