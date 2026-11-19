import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';

import '../services/auth_service.dart';
import '../../../core/network/token_storage.dart';

import 'package:go_router/go_router.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isGoogleLoading = true);

    try {
      final response = await AuthService.signInWithGoogle();

      final data = Map<String, dynamic>.from(response['data']);
      final user = Map<String, dynamic>.from(data['user']);

      final token = data['accessToken'] as String;
      final refreshToken = data['refreshToken'] as String;
      final role = (user['role'] as String).toLowerCase();
      final userName = (user['name'] as String?)?.trim() ?? '';

      final tokenStorage = TokenStorage();

      await tokenStorage.saveToken(token);
      await tokenStorage.saveRefreshToken(refreshToken);
      await tokenStorage.saveRole(role);
      await tokenStorage.saveName(userName);

      if (role == 'doctor') {
        final status = user['verificationStatus']?.toString();
        final rejectionReason = user['rejectionReason']?.toString();

        if (!['Pending', 'Approved', 'Rejected'].contains(status)) {
          await tokenStorage.clearSession();
          throw Exception('Unable to verify doctor account status.');
        }

        await tokenStorage.saveVerificationStatus(status!);
        await tokenStorage.saveRejectionReason(rejectionReason);
      }

      if (!mounted) return;

      switch (role) {
        case 'patient':
          context.go('/patient-dashboard');
          break;

        case 'doctor':
          final status = await tokenStorage.getVerificationStatus();

          if (!mounted) return;

          switch (status) {
            case 'Approved':
              context.go('/doctor-dashboard');
              break;
            case 'Pending':
              context.go('/doctor-pending');
              break;
            case 'Rejected':
              context.go('/doctor-rejected');
              break;
            default:
              await tokenStorage.clearSession();
              if (!mounted) return;
              throw Exception('Invalid doctor verification status.');
          }
          break;

        case 'admin':
          context.go('/admin-dashboard');
          break;

        default:
          await tokenStorage.clearSession();
          throw Exception('Unsupported account role.');
      }
    } catch (e) {
      if (!mounted) return;

      final message = e.toString().replaceFirst('Exception: ', '');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isGoogleLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Healthcare hero section

              Container(
                width: double.infinity,
                height: 260,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                  image: const DecorationImage(
                    image: AssetImage('assets/images/doctor_hero.png'),
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                  ),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),

                child: Stack(
                  children: [
                    // Dark gradient to improve text contrast
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(40),
                          bottomRight: Radius.circular(40),
                        ),
                        gradient: LinearGradient(
                          colors: [
                            Colors.blue.shade900.withValues(alpha: 0.85),
                            Colors.blue.shade800.withValues(alpha: 0.45),
                            Colors.transparent,
                          ],
                          begin: Alignment.bottomLeft,
                          end: Alignment.topRight,
                        ),
                      ),
                    ),

                    // DocNoc branding
                    Positioned(
                      left: 24,
                      right: 24,
                      bottom: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'DocNoc',
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1,
                              shadows: [
                                Shadow(
                                  color: Colors.black26,
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                          ),

                          // const SizedBox(height: 8),

                          // const Text(
                          //   'Your Care. Your Doctor. Your Time.',
                          //   style: TextStyle(
                          //     fontSize: 16,
                          //     fontWeight: FontWeight.w600,
                          //     color: Colors.white,
                          //   ),
                          // ),
                          const SizedBox(height: 6),

                          const Text(
                            'Find, book and manage your healthcare easily.',
                            style: TextStyle(fontSize: 14, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Login form
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Welcome back',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Sign in to continue to your account',
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColors.textSecondary,
                        ),
                      ),

                      const SizedBox(height: 28),

                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Email address',
                          prefixIcon: const Icon(
                            Icons.email_outlined,
                            color: Color(0xFF2563EB),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF1F5F9),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 18,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFFE2E8F0),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFF2563EB),
                              width: 1.5,
                            ),
                          ),
                        ),

                        validator: (value) {
                          final email = value?.trim() ?? '';

                          if (email.isEmpty) {
                            return 'Please enter your email';
                          }

                          final emailRegex = RegExp(
                            r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                          );

                          if (!emailRegex.hasMatch(email)) {
                            return 'Enter a valid email';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                            color: Color(0xFF2563EB),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: const Color(0xFF64748B),
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF1F5F9),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 18,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFFE2E8F0),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFF2563EB),
                              width: 1.5,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your password';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 8),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            context.push('/forgot-password');
                          },
                          child: const Text('Forgot password?'),
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF1565C0), Color(0xFF0284C7)],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF1565C0)
                                      .withValues(alpha: 0.25),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: _isLoading
                                  ? null
                                  : () async {
                                      if (!_formKey.currentState!.validate()) {
                                        return;
                                      }

                                      setState(() {
                                        _isLoading = true;
                                      });

                                      try {
                                        // 1. Send login request to the backend
                                        final response =
                                            await AuthService.login(
                                              email: _emailController.text
                                                  .trim(),
                                              password:
                                                  _passwordController.text,
                                            );

                                        // 2. Extract the response data
                                        final data = Map<String, dynamic>.from(
                                          response['data'],
                                        );

                                        // 3. Extract access token and user information
                                        final token =
                                            data['accessToken'] as String;
                                        final refreshToken =
                                            data['refreshToken'] as String;

                                        final user = Map<String, dynamic>.from(
                                          data['user'],
                                        );

                                        // 4. Extract role and username
                                        final role = (user['role'] as String)
                                            .toLowerCase();

                                        final userName =
                                            (user['name'] as String?)?.trim() ??
                                            '';

                                        final tokenStorage = TokenStorage();

                                        await tokenStorage.saveToken(token);
                                        await tokenStorage.saveRole(role);
                                        await tokenStorage.saveName(userName);
                                        await tokenStorage.saveRefreshToken(
                                          refreshToken,
                                        );

                                        if (role == 'doctor') {
                                          final verificationStatus =
                                              user['verificationStatus']
                                                  ?.toString();

                                          final rejectionReason =
                                              user['rejectionReason']
                                                  ?.toString();

                                          if (verificationStatus == null ||
                                              ![
                                                'Pending',
                                                'Approved',
                                                'Rejected',
                                              ].contains(verificationStatus)) {
                                            await tokenStorage.clearSession();

                                            if (!mounted) return;

                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'Unable to verify your doctor account status. Please try again.',
                                                    ),
                                                    backgroundColor: Colors.red,
                                                  ),
                                                );
                                            return;
                                          }

                                          await tokenStorage
                                              .saveVerificationStatus(
                                                verificationStatus,
                                              );
                                          await tokenStorage
                                              .saveRejectionReason(
                                                rejectionReason,
                                              );
                                        }

                                        if (!mounted) return;

                                        switch (role) {
                                          case 'patient':
                                            context.go('/patient-dashboard');
                                            break;

                                          case 'doctor':
                                            final verificationStatus =
                                                await tokenStorage
                                                    .getVerificationStatus();

                                            switch (verificationStatus) {
                                              case 'Approved':
                                                context.go('/doctor-dashboard');
                                                break;

                                              case 'Pending':
                                                context.go('/doctor-pending');
                                                break;

                                              case 'Rejected':
                                                context.go('/doctor-rejected');
                                                break;

                                              default:
                                                await tokenStorage
                                                    .clearSession();
                                                if (!mounted) return;

                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'Invalid doctor verification status.',
                                                    ),
                                                    backgroundColor: Colors.red,
                                                  ),
                                                );
                                            }
                                            break;

                                          case 'admin':
                                            context.go('/admin-dashboard');
                                            break;

                                          default:
                                            await tokenStorage.clearSession();

                                            if (!mounted) return;

                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'Your account role is not supported.',
                                                    ),
                                                    backgroundColor: Colors.red,
                                                  ),
                                                );
                                        }
                                      } catch (e) {
                                        if (!mounted) return;

                                        final message = e
                                            .toString()
                                            .replaceFirst('Exception: ', '');

                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(message),
                                            backgroundColor: Colors.red,
                                            behavior: SnackBarBehavior.floating,
                                            duration: const Duration(
                                              seconds: 4,
                                            ),
                                          ),
                                        );
                                      } finally {
                                        if (mounted) {
                                          setState(() {
                                            _isLoading = false;
                                          });
                                        }
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text(
                                      'Sign In',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton.icon(
                          onPressed: (_isLoading || _isGoogleLoading)
                              ? null
                              : _handleGoogleSignIn,
                          icon: _isGoogleLoading
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'G',
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                          label: Text(
                            _isGoogleLoading
                                ? 'Connecting to Google...'
                                : 'Continue with Google',
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(color: Color(0xFFCBD5E1)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      const SizedBox(height: 24),

                      const Center(
                        child: Text(
                          'New to Doctor Appointment?',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ),

                      const SizedBox(height: 12),

                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: Material(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () {
                                context.push('/patient-register');
                              },
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.person_add_alt_1_rounded,
                                      color: Color(0xFF2563EB),
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      'Create a patient account',
                                      style: TextStyle(
                                        color: Color(0xFF1D4ED8),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () {
                                context.push('/doctor-register');
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: const Color(0xFFBFDBFE),
                                  ),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.medical_services_rounded,
                                      color: Color(0xFF2563EB),
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      'Register as a doctor',
                                      style: TextStyle(
                                        color: Color(0xFF1D4ED8),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
