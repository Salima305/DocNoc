# Doctor Appointment Booking App

# Product Requirements Document (PRD)

**Version:** 1.0  
**Project:** Doctor Appointment Booking MVP  
**Status:** MVP Implementation Baseline

---

## 1. Product Vision

Build a mobile application that enables patients to discover doctors and book appointments while allowing doctors to manage availability and appointments and administrators to verify doctors.

The application must provide a reliable and accessible appointment booking experience.

---

## 2. Target Users

### Patient

A person looking for a doctor and booking medical consultations.

### Doctor

A medical professional managing their profile, availability, and patient appointments.

### Admin

An authorized administrator responsible for doctor verification and application management.

---

## 3. Platform

- Flutter mobile application.
- Node.js and Express backend.
- MongoDB database.
- REST API communication.
- JWT-based authentication.
- Role-based authorization.

All three user roles are supported within the same Flutter application.

---

## 4. Functional Requirements

### 4.1 Authentication

The system shall support:

- Patient registration.
- Doctor registration.
- Login.
- Logout.
- Password hashing.
- JWT authentication.
- Role-based access control.
- Email verification as a planned requirement.

### 4.2 Patient Requirements

Patients shall be able to:

- View approved doctors.
- Search doctors.
- Filter by specialty.
- View doctor profiles.
- View consultation fees.
- View available appointment slots.
- Book appointments.
- View upcoming appointments.
- View appointment history.
- Cancel appointments according to applicable rules.

### 4.3 Doctor Requirements

Doctors shall be able to:

- Register.
- Manage professional profiles.
- Configure weekly working schedules.
- Configure appointment duration.
- View generated availability.
- Block unavailable dates or periods.
- View confirmed appointments.
- Complete appointments.

Doctors must be approved by Admin before becoming available for patient booking.

### 4.4 Admin Requirements

Administrators shall be able to:

- Login.
- View registered doctors.
- Approve doctor registrations.
- Reject doctor registrations.
- View basic application statistics.

Admin permissions must be enforced by the backend.

---

## 5. Appointment Requirements

### Appointment Booking

The backend shall:

- Validate doctor verification status.
- Validate availability.
- Prevent double booking.
- Reserve the selected slot when payment is initiated.
- Confirm the appointment after the booking/payment workflow succeeds.

### Appointment Status

Supported statuses:

- Confirmed
- Completed
- Cancelled
- No-show

### Appointment Visibility

- Patients see their own appointments.
- Doctors see appointments assigned to them.
- Admin has authorized administrative access.

---

## 6. Scheduling Requirements

- Doctors configure recurring weekly working schedules.
- Backend generates dated availability slots.
- Availability generation uses doctor working periods and appointment duration.
- Doctor leave and blocked periods must be respected.
- Past slots cannot be booked.
- Existing confirmed appointments must remain protected during schedule changes.
- All appointment time calculations must use consistent time-zone handling.

---

## 7. Payment Requirements

The planned payment system uses Razorpay.

Approved booking/payment decisions:

- DEC-001: Instant appointment confirmation after successful booking/payment workflow.
- DEC-002: Temporary slot reservation followed by payment.
- Temporary reservation duration: 7 minutes.
- Backend verifies payment success.
- Payment and appointment statuses are maintained separately.
- Failed or expired reservations must release availability.
- Payment reconciliation must handle delayed payment notifications safely.

Payment integration may be postponed if it threatens core MVP completion.

---

## 8. Non-Functional Requirements

### Security

- Passwords must be securely hashed.
- Authentication must use secure tokens.
- Backend must enforce role-based permissions.
- Sensitive information must not be exposed unnecessarily.
- Secrets must be stored in environment variables.

### Reliability

- Booking must prevent duplicate confirmed appointments.
- API errors must be handled consistently.
- Database operations must preserve booking correctness.

### Usability

- Clear navigation.
- Accessible forms.
- Readable text.
- Loading, success, error, and empty states.
- Consistent UI across roles.

### Maintainability

- Separate models, routes, controllers, services, and middleware.
- Feature-oriented Flutter organization.
- Reusable UI components.
- Clear implementation documentation.

---

## 9. MVP Scope

### Included

- Authentication.
- Role-based access.
- Doctor profiles.
- Doctor approval.
- Weekly schedules.
- Availability generation.
- Appointment booking.
- Double-booking prevention.
- Patient appointments.
- Doctor appointments.
- Basic Admin workflow.

### Deferred

- Video consultations.
- Chat.
- Prescriptions.
- Medical report uploads.
- Advanced medical history.
- Advanced notifications.
- Advanced analytics.
- Production payment processing.

---

## 10. Acceptance Criteria

The MVP shall be considered functional when:

1. Patient can register and login.
2. Doctor can register and login.
3. Admin can approve doctors.
4. Patient can browse approved doctors.
5. Doctor can configure weekly availability.
6. Backend generates appointment slots.
7. Patient can book a slot.
8. Double booking is prevented.
9. Appointment is visible to patient and doctor.
10. Backend enforces role-based authorization.
11. Flutter communicates with the backend.
12. The application can be demonstrated on Android.

---

## 11. Implementation Strategy

Implementation shall prioritize:

1. Backend initialization.
2. MongoDB connection.
3. Authentication.
4. Doctor profile and approval.
5. Doctor scheduling.
6. Availability generation.
7. Appointment booking.
8. Flutter integration.
9. Doctor and Admin workflows.
10. Testing and delivery.

Non-critical features may be postponed to protect the MVP deadline.

---

## 12. Change Management

Any change to approved business rules or architecture must be recorded in the decision log.

Implementation documentation must reflect actual behavior rather than planned behavior alone.

---

## 13. Document Ownership

This PRD is the functional reference for the MVP.

The implementation tracker records actual progress.

The decision log records approved decisions.

The API contract records implemented backend endpoints.
