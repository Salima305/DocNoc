# Scheduling Design

**Version:** 1.0  
**Status:** Approved for MVP implementation

## 1. Scheduling Architecture

The application uses recurring weekly doctor schedules, backend-generated dated availability slots, and separate appointment records.

## 2. DoctorSchedule

Doctors configure recurring working periods for each weekday.

Fields:

- doctorId
- dayOfWeek (1 = Monday, 7 = Sunday)
- workingPeriods
- isActive
- timestamps

Each working period contains:

- startTime
- endTime

Multiple working periods per day are supported.

## 3. Appointment Duration

DoctorProfile contains the default appointment duration in minutes.

Initial supported durations:

- 15 minutes
- 20 minutes
- 30 minutes
- 45 minutes
- 60 minutes

## 4. Availability Generation

Backend generates dated availability slots for the next 14 days.

Slots are generated from:

- DoctorSchedule
- Appointment duration
- Doctor leave
- Date-specific schedule overrides
- Existing appointments
- Current date and time

Only future, valid, bookable slots are displayed to patients.

## 5. Availability

Fields:

- doctorId
- startTime
- endTime
- status
- reservationExpiresAt
- timestamps

Availability status:

- Available
- Reserved
- Booked
- Blocked

## 6. Appointment Booking

A patient selects an available slot.

The backend:

1. Validates doctor approval.
2. Validates slot availability.
3. Atomically reserves the slot.
4. Starts the 7-minute payment reservation.
5. Confirms appointment after successful payment verification.
6. Releases the reservation if payment fails or expires.

## 7. Schedule Changes

Schedule changes apply to future availability.

Existing confirmed appointments must remain unchanged.

The backend must not regenerate or overwrite booked availability.

## 8. Double Booking Prevention

Booking must be protected at the database and backend levels.

Concurrent booking attempts must never produce two confirmed appointments for the same doctor and time interval.

## 9. Time Zone

Doctor schedules are interpreted in the doctor's configured time zone.

Dated appointment and availability timestamps are stored in UTC.

The Flutter application displays dates and times in the appropriate local time zone.
