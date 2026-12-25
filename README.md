# DocNoc

A doctor appointment booking app. Patients find a doctor, book a slot and pay online. Doctors manage their schedule and prescriptions, and an admin approves doctors and handles refunds.

This is an MVP, with a Flutter app and a Node.js API.

## Features

**Patients**

- Register, browse approved doctors and see their available slots
- Book a slot and pay with Razorpay
- View appointments and prescriptions, and write reviews

**Doctors**

- Register and wait for admin approval
- Set a weekly schedule and manage appointments
- Write prescriptions and read reviews

**Admin**

- Approve or reject doctors
- Manage specialties
- Review and process refunds

**Accounts:** email or Google sign-in, password reset by emailed code, and a separate role for patients, doctors and admins.

## How booking works

1. The chosen slot is reserved for the patient for 7 minutes while they pay.
2. The API checks the Razorpay signature, then confirms with Razorpay that the payment was captured for the right amount.
3. The reservation, slot and appointment are updated together in one MongoDB transaction.
4. If the payment arrives after the reservation has expired, it is marked for a refund.

A background job releases expired reservations every 30 seconds, and a unique index allows only one confirmed appointment per slot.

## Tech stack

| Part     | Tools                                           |
| -------- | ----------------------------------------------- |
| App      | Flutter, Riverpod, GoRouter, Dio                |
| Backend  | Node.js, Express, Zod, Nodemailer               |
| Database | MongoDB with Mongoose                           |
| Payments | Razorpay                                        |
| Auth     | JWT with refresh tokens, bcrypt, Google sign-in |

## Run locally

You need Node.js, Flutter and a MongoDB database that supports transactions, such as MongoDB Atlas.

**Backend**

```bash
git clone https://github.com/Salima305/DocNoc.git
cd DocNoc/backend
npm install
```

Create `backend/.env` with the variables below, then run:

```bash
node scripts/seedAdmin.js   # once, to create the admin account
npm run dev
```

**App**, in a second terminal, with an emulator or device running:

```bash
cd DocNoc/frontend
flutter pub get
flutter run
```

A debug build looks for the API on port 5000 of your computer. This works for the Android emulator and the iOS simulator.

## Environment variables

| Name                                          | What it is                              |
| --------------------------------------------- | --------------------------------------- |
| `PORT`                                        | API port, 5000 by default               |
| `MONGODB_URI`                                 | MongoDB connection string               |
| `JWT_ACCESS_SECRET`                           | Long random text used to sign logins    |
| `GOOGLE_CLIENT_ID`                            | Google sign-in                          |
| `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`      | Razorpay test keys                      |
| `GMAIL_USER`, `GMAIL_APP_PASSWORD`            | Account that sends password reset codes |
| `ADMIN_NAME`, `ADMIN_EMAIL`, `ADMIN_PASSWORD` | Used only by the admin seed script      |

## Documentation

Product and design notes are in [docs/](docs), including the [architecture](docs/05-architecture.md) and the [scheduling design](docs/04-scheduling-design.md).

## A problem I solved: payments that arrive too late

A slot is held for 7 minutes while the patient pays. If the payment comes in after that, the slot may already belong to someone else. The API checks the reservation again before confirming, and marks a late payment for a refund instead of booking the slot.
