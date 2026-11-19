import 'package:go_router/go_router.dart';

import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/patient_register_screen.dart';
import '../../features/auth/screens/doctor_register_screen.dart';

import '../../features/patient/screens/patient_dashboard_screen.dart';
import '../../features/patient/screens/doctor_list_screen.dart';
import '../../features/patient/screens/patient_appointments_screen.dart';

import '../../features/doctor/screens/doctor_dashboard_screen.dart';
import '../../features/doctor/screens/doctor_schedule_screen.dart';
import '../../features/doctor/screens/doctor_appointments_screen.dart';

import '../../features/admin/screens/admin_dashboard_screen.dart';
import '../../features/admin/screens/pending_doctors_screen.dart';
import '../../features/admin/screens/specialty_management_screen.dart';
import '../../features/admin/screens/refund_management_screen.dart';
import '../../features/patient/screens/appointment_booking_screen.dart';
import '../../features/patient/models/doctor_model.dart';
import '../../features/patient/screens/patient_prescriptions_screen.dart';
import '../../features/patient/screens/write_review_screen.dart';
import '../../features/patient/screens/my_reviews_screen.dart';
import '../../features/doctor/screens/doctor_reviews_screen.dart';
import '../../features/doctor/screens/doctor_pending_screen.dart';
import '../../features/doctor/screens/doctor_rejected_screen.dart';
import '../../features/doctor/screens/edit_doctor_profile_screen.dart';
import '../../features/patient/screens/patient_profile_screen.dart';
import '../../features/doctor/screens/approved_doctor_profile_screen.dart';
import '../../features/auth/screens/forgot_password_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/patient-register',
      builder: (context, state) => const PatientRegisterScreen(),
    ),
    GoRoute(
      path: '/doctor-register',
      builder: (context, state) => const DoctorRegisterScreen(),
    ),
    GoRoute(
      path: '/patient-dashboard',
      builder: (context, state) => const PatientDashboardScreen(),
    ),
    GoRoute(
      path: '/doctors',
      builder: (context, state) => const DoctorListScreen(),
    ),
    GoRoute(
      path: '/patient-appointments',
      builder: (context, state) => const PatientAppointmentsScreen(),
    ),
    GoRoute(
      path: '/patient-prescriptions',
      builder: (context, state) => const PatientPrescriptionsScreen(),
    ),
    GoRoute(
      path: '/doctor-dashboard',
      builder: (context, state) => const DoctorDashboardScreen(),
    ),
    GoRoute(
      path: '/doctor-pending',
      builder: (context, state) => const DoctorPendingScreen(),
    ),
    GoRoute(
      path: '/doctor-rejected',
      builder: (context, state) => const DoctorRejectedScreen(),
    ),
    GoRoute(
      path: '/doctor-edit-profile',
      builder: (context, state) => const EditDoctorProfileScreen(),
    ),
    GoRoute(
      path: '/doctor-schedule',
      builder: (context, state) => const DoctorScheduleScreen(),
    ),
    GoRoute(
      path: '/doctor-appointments',
      builder: (context, state) => const DoctorAppointmentsScreen(),
    ),
    GoRoute(
      path: '/admin-dashboard',
      builder: (context, state) => const AdminDashboardScreen(),
    ),
    GoRoute(
      path: '/admin/pending-doctors',
      builder: (context, state) => const PendingDoctorsScreen(),
    ),
    GoRoute(
      path: '/admin/specialties',
      builder: (context, state) => const SpecialtyManagementScreen(),
    ),
    GoRoute(
      path: '/admin/refunds',
      builder: (context, state) => const RefundManagementScreen(),
    ),
    GoRoute(
      path: '/appointment-booking',
      builder: (context, state) {
        final doctor = state.extra as DoctorModel;

        return AppointmentBookingScreen(doctor: doctor);
      },
    ),
    GoRoute(
      path: '/write-review',
      builder: (context, state) {
        final extra = state.extra as Map<String, String>;

        return WriteReviewScreen(
          appointmentId: extra['appointmentId']!,
          doctorName: extra['doctorName']!,
        );
      },
    ),
    GoRoute(
      path: '/my-reviews',
      builder: (context, state) => const MyReviewsScreen(),
    ),
    GoRoute(
      path: '/doctor-reviews',
      builder: (context, state) => const DoctorReviewsScreen(),
    ),
    GoRoute(
      path: '/patient-profile',
      builder: (context, state) => const PatientProfileScreen(),
    ),
    GoRoute(
      path: '/doctor-profile',
      builder: (context, state) => const ApprovedDoctorProfileScreen(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
  ],
);
