import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/token_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../services/admin_doctor_service.dart';
import '../../../shared/widgets/logout_dialog.dart';
import '../../auth/services/auth_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late Future<int> _pendingCountFuture;

  @override
  void initState() {
    super.initState();
    _pendingCountFuture = _loadPendingCount();
  }

  Future<int> _loadPendingCount() async {
    try {
      final doctors = await AdminDoctorService.getPendingDoctors();
      return doctors.length;
    } catch (_) {
      return -1;
    }
  }

  void _refreshPendingCount() {
    setState(() {
      _pendingCountFuture = _loadPendingCount();
    });
  }

  Future<void> _logout() async {
    final shouldLogout = await LogoutDialog.show(context);

    if (shouldLogout != true || !mounted) return;

    await AuthService.logout();
    if (!context.mounted) return;
    context.go('/login');
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1265E8), Color(0xFF438CF5), Color(0xFF77A9FA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.20),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            top: -15,
            child: Icon(
              Icons.health_and_safety_outlined,
              size: 115,
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  'ADMINISTRATION',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    letterSpacing: 1.3,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 19),
              const Text(
                'Welcome back!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Manage your healthcare platform and doctor verification from one place.',
                style: TextStyle(
                  color: Colors.white,
                  height: 1.5,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    color: Colors.white,
                    size: 17,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'DocNoc Administration',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.95),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPendingCard() {
    return FutureBuilder<int>(
      future: _pendingCountFuture,
      builder: (context, snapshot) {
        final count = snapshot.data;
        final hasError = count == -1;

        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () async {
              await context.push('/admin/pending-doctors');
              if (mounted) _refreshPendingCount();
            },
            child: Container(
              padding: const EdgeInsets.all(19),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE5ECF7)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF193B70).withValues(alpha: 0.04),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        height: 55,
                        width: 55,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF2FF),
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: const Icon(
                          Icons.medical_services_outlined,
                          color: Color(0xFF1769E8),
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Doctor verification',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Review doctor applications',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 17,
                        color: Color(0xFF7890B0),
                      ),
                    ],
                  ),
                  const SizedBox(height: 19),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F7FF),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.pending_actions_outlined,
                          color: Color(0xFFEF9B32),
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Pending applications',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (snapshot.connectionState == ConnectionState.waiting)
                          const SizedBox(
                            height: 17,
                            width: 17,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else if (hasError)
                          const Text(
                            'Unavailable',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: count! > 0
                                  ? const Color(0xFFFFEBD3)
                                  : const Color(0xFFDFF5E8),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '$count',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: count > 0
                                    ? const Color(0xFFB76A12)
                                    : const Color(0xFF23834D),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String description,
    required Color background,
    required Color iconColor,
    VoidCallback? onTap,
  }) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: iconColor.withValues(alpha: 0.12)),
          ),
          child: Row(
            children: [
              Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 15,
                  color: Color(0xFF7890B0),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F8FF),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'DocNoc Admin',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refreshPendingCount,
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(
              Icons.power_settings_new_rounded,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () async {
            _refreshPendingCount();
            await _pendingCountFuture;
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              _buildWelcomeCard(),
              const SizedBox(height: 30),
              _buildSectionTitle(
                'Platform overview',
                'Your administration workspace',
              ),
              const SizedBox(height: 16),
              _buildPendingCard(),
              const SizedBox(height: 30),
              _buildSectionTitle('Management', 'More administration tools'),
              const SizedBox(height: 15),
              _buildInfoCard(
                icon: Icons.category_outlined,
                title: 'Specialty management',
                description: 'Manage medical specialties',
                background: const Color(0xFFEAF4FF),
                iconColor: const Color(0xFF2878D8),
                onTap: () {
                  context.push('/admin/specialties');
                },
              ),
              const SizedBox(height: 12),
              _buildInfoCard(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Refund management',
                description: 'Review and process refund requests',
                background: const Color(0xFFFFF1E9),
                iconColor: const Color(0xFFE58A52),
                onTap: () {
                  context.push('/admin/refunds');
                },
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  'DocNoc • Healthcare made simpler',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
