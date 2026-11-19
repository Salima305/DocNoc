import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/token_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/logout_dialog.dart';
import '../../auth/services/auth_service.dart';
import 'doctor_reviews_screen.dart';

class DoctorDashboardScreen extends StatefulWidget {
  const DoctorDashboardScreen({super.key});

  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  late Future<String?> _doctorNameFuture;

  @override
  void initState() {
    super.initState();
    _doctorNameFuture = TokenStorage().getName();
  }

  Future<void> _logout(BuildContext context) async {
    final shouldLogout = await LogoutDialog.show(context);

    if (shouldLogout != true || !context.mounted) return;

    await AuthService.logout();
    if (!context.mounted) return;
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'DocNoc | Doctor',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () => _logout(context),
            icon: const Icon(Icons.power_settings_new_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            FutureBuilder<String?>(
              future: _doctorNameFuture,
              builder: (context, snapshot) {
                final name = snapshot.data?.trim() ?? '';

                final displayName = name.isEmpty
                    ? 'Doctor'
                    : name.startsWith('Dr.')
                    ? name
                    : 'Dr. $name';

                return Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5F0FF),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'DOCTOR DASHBOARD',
                        style: TextStyle(
                          color: Color(0xFF315B91),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Welcome, $displayName',
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF16365C),
                        ),
                      ),
                      const SizedBox(height: 9),
                      const Text(
                        'Your practice, schedule and appointments '
                        'in one place.',
                        style: TextStyle(
                          color: Color(0xFF49698D),
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Row(
                        children: [
                          Icon(
                            Icons.calendar_month_rounded,
                            color: Color(0xFF1565C0),
                            size: 19,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Manage your day',
                            style: TextStyle(
                              color: Color(0xFF315B91),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 26),

            const Text(
              'Manage your practice',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 14),

            _DoctorAction(
              icon: Icons.schedule_rounded,
              title: 'Manage schedule',
              subtitle: 'Configure your weekly working hours',
              backgroundColor: const Color(0xFFFFF1E6),
              iconBackground: const Color(0xFFFFE2CA),
              iconColor: const Color(0xFFB76A2D),
              onTap: () => context.push('/doctor-schedule'),
            ),

            const SizedBox(height: 14),

            _DoctorAction(
              icon: Icons.calendar_month_rounded,
              title: 'Appointments',
              subtitle: 'View and manage patient appointments',
              backgroundColor: const Color(0xFFE8F5EE),
              iconBackground: const Color(0xFFD5EBDD),
              iconColor: const Color(0xFF287B52),
              onTap: () => context.push('/doctor-appointments'),
            ),
            _DoctorAction(
              icon: Icons.star_rounded,
              title: 'Patient Reviews',
              subtitle: 'View ratings and feedback from patients',
              backgroundColor: const Color(0xFFF2ECFA),
              iconBackground: const Color(0xFFE5D8F3),
              iconColor: const Color(0xFF795B98),
              onTap: () => context.push('/doctor-reviews'),
            ),
            const SizedBox(height: 14),

            _DoctorAction(
              icon: Icons.person_outline_rounded,
              title: 'My Professional Profile',
              subtitle: 'View your approved professional details',
              backgroundColor: const Color(0xFFEAF1FF),
              iconBackground: const Color(0xFFD8E5FF),
              iconColor: const Color(0xFF4169A8),
              onTap: () => context.push('/doctor-profile'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DoctorAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color backgroundColor;
  final Color iconBackground;
  final Color iconColor;
  final VoidCallback onTap;

  const _DoctorAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.backgroundColor,
    required this.iconBackground,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: iconBackground,
                child: Icon(icon, color: iconColor, size: 25),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF152238),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF526174),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 17,
                color: Color(0xFF64748B),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
