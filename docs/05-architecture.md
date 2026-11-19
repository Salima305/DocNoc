# Doctor Appointment Booking App

# System Architecture

**Version:** 1.0  
**Status:** MVP Architecture Baseline

## 1. Architecture Overview

The application uses a client-server architecture.

- Flutter provides the mobile application.
- Node.js and Express provide backend APIs.
- MongoDB stores application data.
- Mongoose manages database models.
- JWT provides authentication.
- Riverpod manages Flutter application state.
- GoRouter manages navigation.

## 2. System Architecture

```text
Flutter Mobile Application
│
├── Patient Features
├── Doctor Features
├── Admin Features
├── Authentication
├── Riverpod State Management
├── GoRouter Navigation
└── Dio API Client
          │
          ▼
     REST API
          │
          ▼
Node.js + Express Backend
│
├── Routes
├── Controllers
├── Services
├── Middleware
├── Validators
└── Models
          │
          ▼
       MongoDB
```

## 3. Backend Architecture

The backend follows layered architecture.

### Routes

Define API endpoints and connect them to controllers.

### Controllers

Handle HTTP requests and responses.

### Services

Contain application business logic.

### Models

Define MongoDB document structures.

### Middleware

Handle authentication, authorization, and common request processing.

### Validators

Validate incoming request data.

## 4. Backend Folder Structure

```text
backend/
├── config/
│   └── db.js
├── src/
│   ├── models/
│   ├── routes/
│   ├── controllers/
│   ├── services/
│   ├── middleware/
│   ├── validators/
│   └── utils/
├── .env
├── .env.example
├── .gitignore
├── package.json
└── server.js
```

## 5. Flutter Architecture

The Flutter application uses feature-first organization.

```text
frontend/
└── lib/
    ├── core/
    │   ├── network/
    │   ├── router/
    │   ├── theme/
    │   └── utils/
    ├── features/
    │   ├── auth/
    │   ├── patient/
    │   ├── doctor/
    │   └── admin/
    ├── shared/
    │   ├── widgets/
    │   └── models/
    └── main.dart
```

## 6. Flutter Responsibilities

### Riverpod

Application state management and dependency management.

### GoRouter

Navigation and role-based route protection.

### Dio

HTTP communication with the backend.

### Shared Widgets

Reusable UI components and common layouts.

## 7. Authentication Architecture

1. User submits login credentials.
2. Backend validates credentials.
3. Backend generates authentication tokens.
4. Flutter stores tokens securely.
5. Dio attaches access token to API requests.
6. Backend verifies JWT.
7. Authorization middleware validates role permissions.

## 8. Booking Architecture

1. Patient selects a doctor and available slot.
2. Flutter submits booking request.
3. Backend validates doctor approval and availability.
4. Backend atomically reserves the selected slot.
5. Payment workflow is initiated when implemented.
6. Successful payment verification confirms the appointment.
7. Appointment is stored and made visible to patient and doctor.

## 9. Database Models

Core models:

- User
- DoctorProfile
- DoctorSchedule
- Availability
- Appointment

Additional models will be introduced when their features are implemented.

## 10. Security Principles

- Passwords must never be stored in plain text.
- JWT secrets must remain in environment variables.
- Backend authorization is mandatory.
- Patients must not access other patients' appointments.
- Doctors must not access unrelated doctor appointments.
- Admin operations require Admin authorization.
- Sensitive information must not be exposed through API responses.

## 11. Implementation Principles

- Maintain separation of concerns.
- Avoid unnecessary architectural complexity.
- Validate data at API boundaries.
- Use consistent error responses.
- Keep database operations safe.
- Document actual implementation behavior.
- Prefer functional correctness over premature optimization.
