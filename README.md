# University Database

![Entity relationship diagram of the university database](er_diagram.png)

An Oracle SQL schema for the academic side of a university, written for a database course project. It models departments, courses, instructors, students, sections, enrollment and attendance, and it ships with sample data so every table can be queried as soon as the script has run.

The diagram above shows all ten tables with their primary keys (PK), foreign keys (FK) and unique columns (UQ). The `*` marks a NOT NULL column, and each relationship is drawn in crow's foot notation, with `1` on the one side and `N` on the many side.

## Tables

| Table | What it holds |
| --- | --- |
| `Department` | Academic departments, each with a unique name. |
| `Course` | Courses with their credit hours and the department that owns them. |
| `Instructor` | Teaching staff with email and address. |
| `Instructor_Phone` | Instructor phone numbers, one row per number. |
| `Student` | Students with birth date, level and address. |
| `Student_Phone` | Student phone numbers, one row per number. |
| `Section` | A scheduled offering of a course: day, start and end time, hall, and the instructor who teaches it. |
| `Teaches` | Which instructor is assigned to which course, and in what role. |
| `ENROLLS_IN` | Which student is enrolled in which section, with the enrollment date and the grade. |
| `ATTENDS` | Attendance for one student, one section and one session number, with the date and status. |

## Running it

You need Oracle Database 11g or later, and SQL*Plus, SQLcl or SQL Developer to run the script.

```
@university_db.sql
```

The script drops and recreates the ten tables, so run it in a schema where that is acceptable. It creates the tables with named constraints, adds an index for each foreign key, loads the sample data (three rows per table) and commits at the end. Running it again resets everything to the same state.
