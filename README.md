# SCMS-Database-Project
This repository contains our Database Fundamentals & Systems final project. The project is a Student Course Selection Management System (SCMS) designed and implemented using MySQL 8.0.
# Project Description
The system manages departments, students, teachers, courses and course enrollments. It uses primary keys, foreign keys and constraints to maintain data integrity. Secondary indexes are included to support student searches, course searches and enrollment reports.

The database contains five main tables:

department: stores department information
student: stores student information
teacher: stores teacher information
course: stores course information
enrollment: records course selections, semesters and scores
# Repository Files
SCMS_Database_202453080107_202453080105.sql: database structure, constraints, indexes and sample data
E-R diagram.jpg: database entity-relationship diagram
SCMS_Course_Report.docx: complete project report and performance analysis
# Requirements
MySQL 8.0 or later
MySQL Workbench
# How to Import the Database
Download the SQL file from this repository.
Open MySQL Workbench and connect to your MySQL server.
Click Server in the top menu and select Data Import.
Choose Import from Self-Contained File.
Select the downloaded .sql file.
Select a target schema if MySQL Workbench requests one.
Click Start Import.
When the import is complete, refresh the schema list to view the tables.
# Performance Analysis
The project uses EXPLAIN ANALYZE to examine four representative queries. The analysis compares indexed and non-indexed student lookups and reviews execution plans for transcripts, course statistics and student average-score rankings.
