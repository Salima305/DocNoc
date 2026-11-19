import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../widgets/password_requirement_item.dart';
import '../services/auth_service.dart';
import '../models/specialty_model.dart';
import '../services/specialty_service.dart';

class DoctorRegisterScreen extends StatefulWidget {
  const DoctorRegisterScreen({super.key});

  @override
  State<DoctorRegisterScreen> createState() => _DoctorRegisterScreenState();
}

class _DoctorRegisterScreenState extends State<DoctorRegisterScreen> {
  bool _showPasswordRequirements = false;
  bool _isLoading = false;

  Future<void> _registerDoctor() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final experienceText = _experienceController.text.trim();

      await AuthService.registerDoctor(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        phoneNumber: _phoneController.text.trim(),
        specialtyId: _selectedSpecialtyId!,
        qualification: _qualificationController.text.trim(),
        medicalLicenseNumber: _licenseController.text.trim(),
        experienceYears: experienceText.isEmpty
            ? null
            : int.parse(experienceText),
        consultationFee: double.parse(_feeController.text.trim()),
        clinicName: _clinicController.text.trim().isEmpty
            ? null
            : _clinicController.text.trim(),
        clinicAddress: _addressController.text.trim().isEmpty
            ? null
            : _addressController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Registration submitted successfully! Awaiting admin verification.',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF238653),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Doctor registration failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _qualificationController = TextEditingController();
  final _licenseController = TextEditingController();
  final _experienceController = TextEditingController();
  final _clinicController = TextEditingController();
  final _addressController = TextEditingController();
  final _feeController = TextEditingController();
  bool _obscureConfirmPassword = true;
  bool _obscurePassword = true;
  String? _selectedSpecialtyId;

  List<Specialty> _specialties = [];

  bool _isLoadingSpecialties = true;
  String? _specialtyError;

  bool _submitted = false;
  bool _hasMinLength(String password) => password.length >= 8;

  bool _hasUppercase(String password) => RegExp(r'[A-Z]').hasMatch(password);

  bool _hasLowercase(String password) => RegExp(r'[a-z]').hasMatch(password);

  bool _hasNumber(String password) => RegExp(r'[0-9]').hasMatch(password);

  bool _hasSpecialCharacter(String password) =>
      RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\\/\[\];]').hasMatch(password);

  @override
  void initState() {
    super.initState();
    _loadSpecialties();
  }

  Future<void> _loadSpecialties() async {
    try {
      final specialties = await SpecialtyService.getActiveSpecialties();

      if (!mounted) return;

      setState(() {
        _specialties = specialties;
        _isLoadingSpecialties = false;
        _specialtyError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingSpecialties = false;
        _specialtyError = 'Unable to load specialties. Please retry.';
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _qualificationController.dispose();
    _licenseController.dispose();
    _experienceController.dispose();
    _clinicController.dispose();
    _addressController.dispose();
    _feeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Healthcare hero
              Container(
                width: double.infinity,
                height: 220,
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                  image: DecorationImage(
                    image: AssetImage('assets/images/doctor_hero.png'),
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),

                child: Stack(
                  children: [
                    // Dark gradient overlay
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

                    // Back button
                    Positioned(
                      top: 12,
                      left: 12,
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    // DocNoc branding
                    Positioned(
                      left: 24,
                      right: 24,
                      bottom: 28,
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
                          const SizedBox(height: 8),
                          const Text(
                            'Your Care. Your Doctor. Your Time.',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Your healthcare journey starts here.',
                            style: TextStyle(fontSize: 14, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Form
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 22,
                ),
                child: Form(
                  key: _formKey,
                  autovalidateMode: _submitted
                      ? AutovalidateMode.onUserInteraction
                      : AutovalidateMode.disabled,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Doctor Registration',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Enter your details to get started.',
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColors.textSecondary,
                        ),
                      ),

                      const SizedBox(height: 26),

                      _field(
                        controller: _nameController,
                        label: 'Full name',
                        icon: Icons.person_outline,
                        validator: (value) {
                          final name = value?.trim() ?? '';

                          if (name.isEmpty) {
                            return 'Please enter your name';
                          }

                          final nameRegex = RegExp(
                            r"^[a-zA-Z]+(?:[ '-][a-zA-Z]+)*$",
                          );

                          if (!nameRegex.hasMatch(name)) {
                            return 'Enter a valid name using letters only';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      _field(
                        controller: _emailController,
                        label: 'Email address',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          final email = value?.trim() ?? '';

                          if (email.isEmpty) {
                            return 'Please enter your email';
                          }

                          final emailRegex = RegExp(
                            r'^[\w.+-]+@[\w-]+\.[\w.-]+$',
                          );

                          if (!emailRegex.hasMatch(email)) {
                            return 'Enter a valid email';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 18),
                      Focus(
                        onFocusChange: (hasFocus) {
                          setState(() {
                            _showPasswordRequirements = hasFocus;
                          });
                        },
                        child: TextFormField(
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          onChanged: (value) {
                            setState(() {});
                          },
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration:
                              _inputDecoration(
                                'Password',
                                Icons.lock_outline,
                              ).copyWith(
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                              ),

                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your password';
                            }

                            if (value.length < 8) {
                              return 'Minimum 8 characters required';
                            }

                            if (!RegExp(r'[A-Z]').hasMatch(value)) {
                              return 'Include at least one uppercase letter';
                            }

                            if (!RegExp(r'[a-z]').hasMatch(value)) {
                              return 'Include at least one lowercase letter';
                            }

                            if (!RegExp(r'[0-9]').hasMatch(value)) {
                              return 'Include at least one number';
                            }

                            if (!RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=/\\]')
                                .hasMatch(value)) {
                              return 'Include at least one special character';
                            }

                            return null;
                          },
                        ),
                      ),
                      if (_showPasswordRequirements) ...[
                        const Text(
                          'Password must contain:',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const SizedBox(height: 8),

                        PasswordRequirementItem(
                          text: '8 characters minimum',
                          isSatisfied: _hasMinLength(_passwordController.text),
                        ),

                        PasswordRequirementItem(
                          text: 'One uppercase letter (A-Z)',
                          isSatisfied: _hasUppercase(_passwordController.text),
                        ),

                        PasswordRequirementItem(
                          text: 'One lowercase letter (a-z)',
                          isSatisfied: _hasLowercase(_passwordController.text),
                        ),

                        PasswordRequirementItem(
                          text: 'One number (0-9)',
                          isSatisfied: _hasNumber(_passwordController.text),
                        ),

                        PasswordRequirementItem(
                          text: 'One special character',
                          isSatisfied: _hasSpecialCharacter(
                            _passwordController.text,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),

                      // Confirm Password
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirmPassword,
                        decoration:
                            _inputDecoration(
                              'Confirm password',
                              Icons.lock_outline,
                            ).copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureConfirmPassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscureConfirmPassword =
                                        !_obscureConfirmPassword;
                                  });
                                },
                              ),
                            ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password';
                          }

                          if (value != _passwordController.text) {
                            return 'Passwords do not match';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      _field(
                        controller: _phoneController,
                        label: 'Phone number',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        autovalidateMode: AutovalidateMode.onUnfocus,
                        validator: (value) {
                          final phone = value?.trim() ?? '';

                          if (phone.isEmpty) {
                            return 'Please enter your phone number';
                          }

                          if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
                            return 'Enter a valid 10-digit phone number';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      // Specialization dropdown
                      if (_isLoadingSpecialties)
                        const Center(child: CircularProgressIndicator())
                      else if (_specialtyError != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _specialtyError!,
                              style: const TextStyle(color: Colors.red),
                            ),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _isLoadingSpecialties = true;
                                });
                                _loadSpecialties();
                              },
                              child: const Text('Retry'),
                            ),
                          ],
                        )
                      else
                        DropdownButtonFormField<String>(
                          value: _selectedSpecialtyId,
                          decoration: _decoration(
                            'Specialization',
                            Icons.medical_services_outlined,
                          ),
                          items: _specialties.map((specialty) {
                            return DropdownMenuItem<String>(
                              value: specialty.id,
                              child: Text(specialty.name),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedSpecialtyId = value;
                            });
                          },
                          validator: (value) => value == null
                              ? 'Please select specialization'
                              : null,
                        ),

                      const SizedBox(height: 18),

                      _field(
                        controller: _qualificationController,
                        label: 'Qualification',
                        icon: Icons.school_outlined,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Please enter qualification'
                            : null,
                      ),

                      const SizedBox(height: 18),

                      _field(
                        controller: _licenseController,
                        label: 'Medical license number',
                        icon: Icons.verified_user_outlined,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Please enter license number'
                            : null,
                      ),

                      const SizedBox(height: 18),

                      _field(
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return null;
                          }

                          final experience = int.tryParse(value);

                          if (experience == null || experience < 0) {
                            return 'Enter valid experience in years';
                          }

                          return null;
                        },
                        controller: _experienceController,
                        label: 'Experience (years) - Optional',
                        icon: Icons.work_outline,
                        keyboardType: TextInputType.number,
                      ),

                      const SizedBox(height: 18),

                      _field(
                        controller: _clinicController,
                        label: 'Clinic name - Optional',
                        icon: Icons.local_hospital_outlined,
                      ),

                      const SizedBox(height: 18),

                      _field(
                        controller: _addressController,
                        label: 'Clinic address - Optional',
                        icon: Icons.location_on_outlined,
                      ),

                      const SizedBox(height: 18),

                      _field(
                        controller: _feeController,
                        label: 'Consultation fee',
                        icon: Icons.currency_rupee,

                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (value) {
                          final fee = double.tryParse(value ?? '');

                          if (fee == null || fee <= 0) {
                            return 'Enter a valid consultation fee';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 28),

                      // Register button
                      SizedBox(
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
                                    setState(() {
                                      _submitted = true;
                                    });

                                    if (!_formKey.currentState!.validate()) {
                                      return;
                                    }

                                    await _registerDoctor();
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                            ),
                            child: const Text(
                              'Register as Doctor',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      Center(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Already have an account? Sign In'),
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

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    AutovalidateMode? autovalidateMode,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: _decoration(label, icon),
      validator: validator,
      autovalidateMode: autovalidateMode,
    );
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF2563EB)),
      filled: true,
      fillColor: const Color(0xFFF1F5F9),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF2563EB)),
      filled: true,
      fillColor: const Color(0xFFF1F5F9),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
      ),
    );
  }
}
