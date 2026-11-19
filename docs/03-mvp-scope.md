# Doctor Appointment Booking App

## MVP Scope & Feature Prioritization

**Version:** 1.0  
**Project Type:** Mobile Application  
**Deadline:** 48 Hours  
**Status:** Approved for MVP Implementation

---

## 1. MVP Objective

Build a functional Doctor Appointment Booking application that demonstrates the complete core appointment booking workflow through a single Flutter mobile application.

The MVP must demonstrate:

- Patient authentication and doctor discovery.
- Doctor profile and availability management.
- Appointment booking and double-booking prevention.
- Doctor appointment management.
- Basic Admin doctor verification.
- Role-based access control.
- Backend and database integration.

The application must be understandable, functional, and demonstrable during the technical interview.

---

## 2. Technology Stack

### Frontend

- Flutter
- Dart
- Riverpod
- GoRouter
- Dio

### Backend

- Node.js
- Express.js
- MongoDB
- Mongoose
- JWT Authentication
- Zod validation

### Development

- Git and GitHub
- MongoDB Atlas
- Android APK

---

## 3. User Roles

The application contains three roles:

### Patient

- Register and login.
- Browse approved doctors.
- View doctor profiles.
- View available appointment slots.
- Book appointments.
- View their appointments.
- Cancel appointments.

### Doctor

- Login.
- Manage doctor profile.
- Manage availability.
- View appointments.
- Confirmed appointments appear automatically.
- Complete appointments.
- View basic patient appointment information.

### Admin

- Login.
- View registered doctors.
- Approve or reject doctor registrations.
- Manage doctor verification status.
- View basic application statistics.

All three roles are supported within one Flutter application.

---

## 4. MVP Features

### P0 — Must Have

#### Authentication

- Patient registration.
- Doctor registration.
- Admin account.
- Login and logout.
- JWT authentication.
- Role-based authorization.

#### Doctor Discovery

- Doctor listing.
- Doctor profile.
- Specialty information.
- Consultation fee.
- Basic search/filtering.

#### Doctor Availability

- Doctor creates available appointment slots.
- Patient sees available slots.
- Booked slots become unavailable.

#### Appointment Booking

- Patient selects doctor and slot.
- Backend validates doctor approval.
- Backend validates slot availability.
- Backend prevents double booking.
- Appointment is confirmed after successful booking/payment workflow.
- Patient can view confirmed appointments.

#### Doctor Workflow

- View appointments.
- View appointment details.
- Complete appointments.

#### Admin Workflow

- View doctors awaiting approval.
- Approve or reject doctors.
- Only approved doctors are available for booking.

---

### P1 — Implement If Time Permits

- Appointment cancellation.
- Rescheduling.
- Basic dashboard statistics.
- Improved loading and error states.
- Payment integration using Razorpay test mode.
- Basic appointment reminders.

---

### P2 — Post-MVP

- Video consultation.
- Real-time chat.
- Prescription PDF generation.
- Medical report uploads.
- Patient medical history.
- Ratings and reviews.
- Advanced analytics.
- Push notifications.
- Advanced search filters.
- Production payment processing.

---

## 5. Core Business Rules

### Doctor Verification

- Doctors must be approved by Admin before becoming bookable.
- Unapproved doctors cannot receive patient bookings.

### Appointment Confirmation

- Normal patient bookings do not require doctor approval.
- Appointment becomes confirmed immediately after the booking/payment process succeeds.

### Payment

- Payment flow uses temporary slot reservation followed by payment.
- A slot is temporarily reserved for 7 minutes.
- Successful payment verification results in appointment confirmation.
- Failed or expired payment releases the temporary reservation.
- Payment and appointment statuses are maintained separately.

### Double Booking

- Backend must validate slot availability.
- Database must prevent duplicate bookings.
- Concurrent booking attempts must not result in two confirmed appointments for the same slot.

### Appointment Lifecycle

- Confirmed
- Completed
- Cancelled
- No-show

### Authorization

- Patients can access only their own appointments.
- Doctors can access appointments assigned to them.
- Admin has authorized management access.
- Backend enforces all role permissions.

---

## 6. MVP Architecture

### Flutter Application

- Feature-first organization.
- Riverpod for state management.
- GoRouter for navigation.
- Dio for API communication.
- Separate patient, doctor, and admin experiences.
- Shared authentication and common components.

### Backend

- Routes.
- Controllers.
- Services.
- Models.
- Middleware.
- Validators.
- Configuration.

### Database

- User.
- DoctorProfile.
- Availability.
- Appointment.

Additional collections will be introduced only when required by implemented features.

---

## 7. MVP Success Criteria

The MVP is considered successful when:

1. Patient can register and login.
2. Doctor can register and login.
3. Admin can approve doctors.
4. Patient can browse approved doctors.
5. Doctor can create availability.
6. Patient can select an available slot.
7. Patient can successfully book an appointment.
8. The appointment appears in patient and doctor dashboards.
9. The same slot cannot be booked twice.
10. Role-based access is enforced.
11. Flutter communicates successfully with the backend.
12. The application can be demonstrated on Android.

---

## 8. Implementation Priority

1. Project initialization.
2. Backend configuration and database connection.
3. Authentication and authorization.
4. Doctor profile and approval.
5. Doctor availability.
6. Appointment booking.
7. Flutter authentication.
8. Patient booking workflow.
9. Doctor dashboard.
10. Admin dashboard.
11. Testing and bug fixing.
12. APK generation.
13. Interview preparation.

---

## 9. Development Principles

- Preserve the approved project architecture.
- Do not invent API endpoints or business rules.
- Maintain separation between routes, controllers, services, and models.
- Validate data on both frontend and backend.
- Prevent double booking at the database/backend level.
- Maintain clear error handling.
- Explain implementation decisions.
- Document actual implemented APIs.
- Prioritize functional correctness over unnecessary complexity.
- Maintain an implementation tracker.

---

## 10. Deadline Strategy

The project has a strict 48-hour implementation deadline.

Core booking functionality is the highest priority.

Payment integration, video consultation, chat, and advanced features may be postponed if they threaten completion of the core workflow.

The final deliverable must be a working, demonstrable mobile application with backend integration and interview-ready architectural understanding.
