# Doctor Appointment Booking App

# Architecture & Business Decision Log

**Version:** 1.0  
**Purpose:** Record approved decisions and prevent accidental changes.

---

## DEC-001 — Appointment Confirmation Model

**Status:** Approved

### Decision

Normal patient bookings do not require doctor approval.

After successful booking/payment processing, the appointment becomes immediately confirmed.

### Implications

- Doctor verification remains mandatory.
- Only approved doctors can receive bookings.
- Doctor receives confirmed appointments automatically.
- Normal bookings do not use PendingDoctorApproval.

---

## DEC-002 — Payment and Slot Reservation

**Status:** Approved

### Decision

Use temporary slot reservation followed by payment.

### Rules

- Selected slot is temporarily reserved.
- Payment window is 7 minutes.
- Successful payment verification confirms the appointment.
- Failed payment releases the reservation.
- Expired reservation releases the slot.
- Backend handles delayed payment confirmation safely.
- Payment status and appointment status remain separate.

---

## DEC-003 — Doctor Scheduling Architecture

**Status:** Approved

### Decision

Use recurring weekly schedules with backend-generated dated availability slots.

### Rules

- Doctor defines weekly working periods.
- Doctor selects appointment duration.
- Backend generates availability for the next 14 days.
- Doctor leave and blocked periods are respected.
- Existing confirmed appointments remain protected.
- Booking must prevent double booking.

---

## DEC-004 — Application Roles

**Status:** Approved

### Decision

Use one Flutter mobile application supporting:

- Patient
- Doctor
- Admin

Backend authorization determines access permissions.

---

## DEC-005 — MVP Prioritization

**Status:** Approved

### Decision

Core booking functionality takes priority over advanced healthcare features.

### Priority

1. Authentication
2. Doctor verification
3. Doctor scheduling
4. Availability generation
5. Appointment booking
6. Double-booking prevention
7. Role dashboards
8. Testing and APK delivery

### Deferred Features

- Video consultations
- Chat
- Advanced medical records
- Advanced notifications
- Advanced analytics

---

## DEC-006 — Project Initialization

**Status:** Approved

### Decision

Start a fresh project workspace.

The older Doctor Appointment Booking project remains untouched.

The new project uses separate backend, frontend, and documentation folders.

---

## Change Management

Any modification to an approved decision must:

1. Explain the reason.
2. Identify affected features.
3. Obtain approval.
4. Update this document.
5. Update affected implementation documents.

## DEC-007 — Appointment Cancellation and Refund Policy

**Status:** Approved

### Decision

Refund eligibility depends on who cancels the appointment.

### Rules

1. Patient cancellation: No refund by default.
2. Patient no-show: No refund.
3. Doctor cancellation: Full refund.
4. Hospital cancellation: Full refund.
5. Successful payment without confirmed appointment: Full refund.
6. Refund processing is Admin-managed for the MVP.
7. Payment status and appointment status remain separate.

### Implementation

- Refund eligibility must be validated by the backend.
- Refund processing must be recorded.
- Admin must be able to review refund-required payments.
- A refund must never automatically change an appointment
  to Completed or Cancelled.
