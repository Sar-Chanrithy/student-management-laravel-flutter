# Student Management System (Laravel 12 + PostgreSQL + Flutter)

A complete, beginner-friendly **Student Management System** built for a university Mobile Application Development group project. It consists of a **Laravel 12 REST API** backed by **PostgreSQL** and a **Flutter (Material Design 3)** mobile application.

---

## Features

- **Home Dashboard:** Real-time totals for Students, Courses, and Enrollments, quick action buttons, and recent students list.
- **Student Management (CRUD):** List students with live search (name, email, phone), view full details + enrolled courses, add new students, edit student info, and delete with confirmation dialog.
- **Course Management (CRUD):** View all courses with descriptions and enrollment counts, plus add, edit, and delete courses.
- **Enrollment Management:** Enroll a student in a course with a date picker, prevent duplicate enrollments, view all enrollments, and remove enrollments.
- **Validation & Error Handling:** Both frontend form validation and backend Laravel Form Request validation with consistent JSON responses.

---

## Technology Stack

| Layer | Technology |
| :--- | :--- |
| **Backend** | Laravel 12, PHP 8.2+, Eloquent ORM, RESTful API |
| **Database** | PostgreSQL |
| **Mobile** | Flutter, Dart, Material Design 3, `http` package |
| **API Testing** | Postman (`postman/student_management_system.postman_collection.json`) |

---

## Database Design (3 Tables)

```mermaid
erDiagram
    STUDENTS ||--o{ ENROLLMENTS : has_many
    COURSES ||--o{ ENROLLMENTS : has_many

    STUDENTS {
        bigint id PK
        varchar name
        varchar gender
        varchar email UK
        varchar phone
        text address
        timestamp created_at
        timestamp updated_at
    }

    COURSES {
        bigint id PK
        varchar course_name
        text description
        timestamp created_at
        timestamp updated_at
    }

    ENROLLMENTS {
        bigint id PK
        bigint student_id FK
        bigint course_id FK
        date enrollment_date
        timestamp created_at
        timestamp updated_at
    }
```

- `Student` **hasMany** `Enrollments`
- `Course` **hasMany** `Enrollments`
- `Enrollment` **belongsTo** `Student` and **belongsTo** `Course`
- Foreign keys use `ON DELETE CASCADE`, and `(student_id, course_id)` has a unique constraint to prevent duplicate enrollment.

---

## Project Structure

```text
Final-Project/
├── backend/       # Laravel 12 REST API + PostgreSQL migrations & seeders
├── mobile/        # Flutter Material Design 3 mobile app
├── postman/       # Postman collection for testing all endpoints
└── README.md
```

---

## Backend Installation (Laravel 12 + PostgreSQL)

1. **Create the PostgreSQL database** (using pgAdmin or `psql`):
   ```sql
   CREATE DATABASE student_management;
   ```
2. **Configure environment variables** in `backend/.env`:
   ```env
   DB_CONNECTION=pgsql
   DB_HOST=127.0.0.1
   DB_PORT=5432
   DB_DATABASE=student_management
   DB_USERNAME=postgres
   DB_PASSWORD=YOUR_POSTGRES_PASSWORD
   ```
3. **Install dependencies, run migrations & seed sample data:**
   ```bash
   cd backend
   composer install
   php artisan key:generate
   php artisan migrate --seed
   ```
4. **Run the Laravel API server:**
   - For **Android Emulator** or local Postman testing:
     ```bash
     php artisan serve
     ```
   - For a **physical Android phone** on the same Wi-Fi network:
     ```bash
     php artisan serve --host=0.0.0.0 --port=8000
     ```
5. **Run automated API tests:**
   ```bash
   php artisan test
   ```

---

## Mobile Installation (Flutter)

1. **Install Flutter packages:**
   ```bash
   cd mobile
   flutter pub get
   ```
2. **Configure the API Base URL** in `mobile/lib/config/api_config.dart`:
   - **Android Emulator (default):**
     ```dart
     http://10.0.2.2:8000/api
     ```
   - **Physical Android Phone:** Find your PC's IPv4 address (`ipconfig` on Windows), then update `defaultValue` in `mobile/lib/config/api_config.dart` OR pass it at runtime:
     ```bash
     flutter run --dart-define=API_BASE_URL=http://YOUR_COMPUTER_IP:8000/api
     ```
3. **Run the Flutter app:**
   ```bash
   flutter run
   ```

---

## API Endpoint Documentation

Base URL: `http://127.0.0.1:8000/api`

### Students
| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `GET` | `/api/students` | List all students (supports `?search=keyword`) |
| `GET` | `/api/students/{id}` | Get student details + enrolled courses |
| `POST` | `/api/students` | Create a new student |
| `PUT` | `/api/students/{id}` | Update a student |
| `DELETE` | `/api/students/{id}` | Delete a student |

**Create / Update Student JSON Body:**
```json
{
  "name": "Sokha Dara",
  "gender": "Male",
  "email": "sokha.dara@university.edu",
  "phone": "+855 12 345 678",
  "address": "Street 271, Toul Kork, Phnom Penh"
}
```

### Courses
| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `GET` | `/api/courses` | List all courses |
| `GET` | `/api/courses/{id}` | Get course details + enrolled students |
| `POST` | `/api/courses` | Create a new course |
| `PUT` | `/api/courses/{id}` | Update a course |
| `DELETE` | `/api/courses/{id}` | Delete a course |

### Enrollments
| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `GET` | `/api/enrollments` | List all enrollments with student & course info |
| `POST` | `/api/enrollments` | Enroll a student in a course |
| `DELETE` | `/api/enrollments/{id}` | Delete an enrollment |

**Create Enrollment JSON Body:**
```json
{
  "student_id": 1,
  "course_id": 2,
  "enrollment_date": "2026-12-11"
}
```

---

## Testing with Postman

1. Open **Postman** → click **Import**.
2. Select `postman/student_management_system.postman_collection.json`.
3. Start Laravel (`php artisan serve`).
4. Run the requests in **Students**, **Courses**, and **Enrollments** and take screenshots for your presentation slides.
