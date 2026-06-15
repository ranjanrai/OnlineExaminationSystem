# Online Examination System

Java/Jakarta Servlet, JSP, JDBC, and MySQL implementation based on the uploaded project report.

## Features

- Admin login with user management and result monitoring.
- Teacher login with exam creation, question-bank management, and student performance reports.
- Student registration, login, exam attempt, automatic MCQ evaluation, and instant result view.
- MySQL relational schema for users, exams, questions, answers, and results.
- Role-based redirects and server-side session checks.
- Passwords stored as SHA-256 hashes for a safer academic demo than plain text storage.

## Setup

1. Install JDK 17, MySQL, Maven, and a Jakarta Servlet 6 compatible server such as Apache Tomcat 10.1.
2. Import `database/schema.sql` into MySQL.
3. Keep the default database credentials or set environment variables:
   - `OES_DB_URL`
   - `OES_DB_USER`
   - `OES_DB_PASSWORD`
4. Build the WAR:

```bash
mvn clean package
```

5. Deploy `target/OnlineExaminationSystem.war` to Tomcat.

## Demo Accounts

All seeded accounts use password `123456`.

| Role | Email |
| --- | --- |
| Admin | admin@oes.local |
| Teacher | teacher@oes.local |
| Student | student@oes.local |

## Project Structure

```text
database/schema.sql
src/main/java/com/oes/controller
src/main/java/com/oes/util
src/main/webapp
```

## Notes

This implementation focuses on the report's core academic requirements: user roles, exam management, question management, answer submission, automatic evaluation, result generation, and reporting. Production deployment should add HTTPS, stronger password hashing such as BCrypt, CSRF protection, audit logs, and optional proctoring.
