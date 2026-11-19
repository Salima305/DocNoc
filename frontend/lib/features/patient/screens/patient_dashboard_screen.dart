import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/token_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/logout_dialog.dart';
import '../../auth/services/auth_service.dart';

class PatientDashboardScreen extends StatefulWidget {
  const PatientDashboardScreen({super.key});

  @override
  State<PatientDashboardScreen> createState() => _PatientDashboardScreenState();
}

class _PatientDashboardScreenState extends State<PatientDashboardScreen> {
  late Future<String?> _patientNameFuture;

  @override
  void initState() {
    super.initState();
    _patientNameFuture = TokenStorage().getName();
  }

  Future<void> _logout() async {
    final shouldLogout = await LogoutDialog.show(context);

    if (shouldLogout != true || !mounted) return;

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
          'DocNoc | Patient',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.power_settings_new_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Welcome banner
            FutureBuilder<String?>(
              future: _patientNameFuture,
              builder: (context, snapshot) {
                final name = snapshot.data?.trim() ?? '';

                final displayName = name.isEmpty ? 'there' : name;

                return Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5F0FF),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD2E5FF),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.health_and_safety_rounded,
                              color: Color(0xFF315B91),
                              size: 30,
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.favorite_rounded,
                            color: Color(0xFF719ACB),
                            size: 25,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'PATIENT DASHBOARD',
                        style: TextStyle(
                          color: Color(0xFF315B91),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),

                      const SizedBox(height: 9),

                      Text(
                        'Hello, $displayName!',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF16365C),
                        ),
                      ),

                      const SizedBox(height: 9),

                      const Text(
                        'Your health matters. Find trusted doctors, '
                        'manage appointments and keep your '
                        'prescriptions in one place.',
                        style: TextStyle(
                          color: Color(0xFF49698D),
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),

                      const SizedBox(height: 17),

                      const Row(
                        children: [
                          Icon(
                            Icons.favorite_border_rounded,
                            color: Color(0xFF315B91),
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Your health, our priority.',
                            style: TextStyle(
                              color: Color(0xFF315B91),
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 28),

            // Main actions
            const Text(
              'Your healthcare',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Everything you need for your health journey.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),

            const SizedBox(height: 18),

            _PatientAction(
              icon: Icons.search_rounded,
              title: 'Find a doctor',
              subtitle: 'Explore specialists and book an appointment',
              backgroundColor: const Color(0xFFFFF1E6),
              iconBackground: const Color(0xFFFFE2CA),
              iconColor: const Color(0xFFB76A2D),
              onTap: () => context.push('/doctors'),
            ),

            const SizedBox(height: 14),

            _PatientAction(
              icon: Icons.calendar_month_rounded,
              title: 'My appointments',
              subtitle: 'Manage your upcoming and past visits',
              backgroundColor: const Color(0xFFE8F5EE),
              iconBackground: const Color(0xFFD5EBDD),
              iconColor: const Color(0xFF287B52),
              onTap: () => context.push('/patient-appointments'),
            ),

            const SizedBox(height: 14),

            _PatientAction(
              icon: Icons.medication_liquid_rounded,
              title: 'My prescriptions',
              subtitle: 'View medicines and instructions from doctors',
              backgroundColor: const Color(0xFFF2ECFA),
              iconBackground: const Color(0xFFE5D8F3),
              iconColor: const Color(0xFF795B98),
              onTap: () => context.push('/patient-prescriptions'),
            ),
            const SizedBox(height: 14),

            _PatientAction(
              icon: Icons.star_rounded,
              title: 'My reviews',
              subtitle: 'View the feedback you have shared with doctors',
              backgroundColor: const Color(0xFFFFF0F0),
              iconBackground: const Color(0xFFFFDEDE),
              iconColor: const Color(0xFFB85C65),
              onTap: () => context.push('/my-reviews'),
            ),
            const SizedBox(height: 14),

            _PatientAction(
              icon: Icons.person_outline_rounded,
              title: 'My Profile',
              subtitle: 'View and update your personal information',
              backgroundColor: const Color(0xFFEAF1FF),
              iconBackground: const Color(0xFFD8E5FF),
              iconColor: const Color(0xFF4169A8),
              onTap: () => context.push('/patient-profile'),
            ),
            const SizedBox(height: 25),

            // Footer information
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5E9),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    color: Color(0xFFB76A2D),
                    size: 23,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'A little reminder',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF995A2B),
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Keep your appointments and follow '
                          'your doctor’s instructions for better care.',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: Color(0xFF795333),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }
}

class _PatientAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color backgroundColor;
  final Color iconBackground;
  final Color iconColor;
  final VoidCallback onTap;

  const _PatientAction({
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
                        fontSize: 12,
                        color: Color(0xFF526174),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Color(0xFF64748B),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
