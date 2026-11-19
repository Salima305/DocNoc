import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/token_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/models/specialty_model.dart';
import '../../auth/services/specialty_service.dart';
import '../services/doctor_profile_service.dart';

class EditDoctorProfileScreen extends StatefulWidget {
  const EditDoctorProfileScreen({super.key});

  @override
  State<EditDoctorProfileScreen> createState() =>
      _EditDoctorProfileScreenState();
}

class _EditDoctorProfileScreenState extends State<EditDoctorProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _qualificationController = TextEditingController();
  final _licenseController = TextEditingController();
  final _experienceController = TextEditingController();
  final _clinicController = TextEditingController();
  final _addressController = TextEditingController();
  final _feeController = TextEditingController();
  final _bioController = TextEditingController();

  List<Specialty> _specialties = [];
  String? _selectedSpecialtyId;

  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final results = await Future.wait([
        DoctorProfileService.getMyProfile(),
        SpecialtyService.getActiveSpecialties(),
      ]);

      final profile = Map<String, dynamic>.from(results[0] as Map);
      final specialties = results[1] as List<Specialty>;

      if (!mounted) return;

      final specialtyId = profile['specialtyId'] is Map
          ? profile['specialtyId']['_id']?.toString()
          : profile['specialtyId']?.toString();

      setState(() {
        _specialties = specialties;

        _selectedSpecialtyId =
            specialtyId != null &&
                specialties.any((item) => item.id == specialtyId)
            ? specialtyId
            : null;

        _qualificationController.text =
            profile['qualification']?.toString() ?? '';

        _licenseController.text =
            profile['medicalLicenseNumber']?.toString() ?? '';

        _experienceController.text = (profile['experienceYears'] ?? 0)
            .toString();

        _clinicController.text = profile['clinicName']?.toString() ?? '';

        _addressController.text = profile['clinicAddress']?.toString() ?? '';

        _feeController.text = (profile['consultationFee'] ?? '').toString();

        _bioController.text = profile['bio']?.toString() ?? '';

        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _submitProfile() async {
    if (_isSubmitting) return;

    if (!_formKey.currentState!.validate()) return;

    if (_selectedSpecialtyId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a specialization.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await DoctorProfileService.updateProfile(
        specialtyId: _selectedSpecialtyId!,
        qualification: _qualificationController.text.trim(),
        medicalLicenseNumber: _licenseController.text.trim(),
        experienceYears: int.parse(_experienceController.text.trim()),
        clinicName: _clinicController.text.trim(),
        clinicAddress: _addressController.text.trim(),
        consultationFee: double.parse(_feeController.text.trim()),
        bio: _bioController.text.trim(),
      );

      await TokenStorage().saveVerificationStatus('Pending');
      await TokenStorage().saveRejectionReason(null);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile resubmitted successfully!'),
          backgroundColor: Color(0xFF238653),
          behavior: SnackBarBehavior.floating,
        ),
      );

      context.go('/doctor-pending');
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to resubmit profile: $error'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  void dispose() {
    _qualificationController.dispose();
    _licenseController.dispose();
    _experienceController.dispose();
    _clinicController.dispose();
    _addressController.dispose();
    _feeController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Edit Doctor Profile'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
            ? _buildError()
            : _buildForm(),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 44),
            const SizedBox(height: 12),
            Text(_errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _errorMessage = null;
                });
                _loadProfile();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Update your professional details',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Correct the information mentioned in the rejection reason '
              'and resubmit your application.',
              style: TextStyle(color: AppColors.textSecondary, height: 1.5),
            ),
            const SizedBox(height: 24),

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
                setState(() => _selectedSpecialtyId = value);
              },
              validator: (value) =>
                  value == null ? 'Please select specialization' : null,
            ),

            const SizedBox(height: 18),
            _field(
              controller: _qualificationController,
              label: 'Qualification',
              icon: Icons.school_outlined,
              requiredField: true,
            ),
            const SizedBox(height: 18),
            _field(
              controller: _licenseController,
              label: 'Medical license number',
              icon: Icons.verified_user_outlined,
              requiredField: true,
            ),
            const SizedBox(height: 18),
            _field(
              controller: _experienceController,
              label: 'Experience (years)',
              icon: Icons.work_outline,
              keyboardType: TextInputType.number,
              requiredField: true,
              validator: (value) {
                final number = int.tryParse(value?.trim() ?? '');
                if (number == null || number < 0) {
                  return 'Enter valid experience in years';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            _field(
              controller: _clinicController,
              label: 'Clinic name',
              icon: Icons.local_hospital_outlined,
            ),
            const SizedBox(height: 18),
            _field(
              controller: _addressController,
              label: 'Clinic address',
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
              requiredField: true,
              validator: (value) {
                final fee = double.tryParse(value?.trim() ?? '');
                if (fee == null || fee <= 0) {
                  return 'Enter a valid consultation fee';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            _field(
              controller: _bioController,
              label: 'Professional bio',
              icon: Icons.description_outlined,
              maxLines: 4,
            ),
            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Submit for Verification',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    bool requiredField = false,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: _decoration(label, icon),
      validator:
          validator ??
          (requiredField
              ? (value) => value == null || value.trim().isEmpty
                    ? 'Please enter $label'
                    : null
              : null),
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
}
