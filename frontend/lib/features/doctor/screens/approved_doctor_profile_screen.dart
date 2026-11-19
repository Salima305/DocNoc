import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import '../../../core/network/token_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../services/doctor_profile_service.dart';

class ApprovedDoctorProfileScreen extends StatefulWidget {
  const ApprovedDoctorProfileScreen({super.key});

  @override
  State<ApprovedDoctorProfileScreen> createState() =>
      _ApprovedDoctorProfileScreenState();
}

class _ApprovedDoctorProfileScreenState
    extends State<ApprovedDoctorProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _clinicNameController = TextEditingController();
  final _clinicAddressController = TextEditingController();
  final _consultationFeeController = TextEditingController();
  final _bioController = TextEditingController();

  Map<String, dynamic>? _profile;
  String? _doctorName;
  String? _errorMessage;

  bool _isLoading = true;
  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _clinicNameController.dispose();
    _clinicAddressController.dispose();
    _consultationFeeController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final results = await Future.wait([
        DoctorProfileService.getMyProfile(),
        TokenStorage().getName(),
      ]);

      if (!mounted) return;

      final profile = results[0] as Map<String, dynamic>;

      setState(() {
        _profile = profile;
        _doctorName = results[1] as String?;
        _clinicNameController.text = profile['clinicName']?.toString() ?? '';
        _clinicAddressController.text =
            profile['clinicAddress']?.toString() ?? '';
        _consultationFeeController.text =
            profile['consultationFee']?.toString() ?? '';
        _bioController.text = profile['bio']?.toString() ?? '';
        _isLoading = false;
        _errorMessage = null;
      });
    } on DioException catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage =
            error.response?.data?['message']?.toString() ??
            'Unable to load your profile.';
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Something went wrong while loading your profile.';
        _isLoading = false;
      });
    }
  }

  String _value(String key, {String fallback = 'Not provided'}) {
    final value = _profile?[key];

    if (value == null || value.toString().trim().isEmpty) {
      return fallback;
    }

    return value.toString();
  }

  void _startEditing() {
    _clinicNameController.text = _profile?['clinicName']?.toString() ?? '';
    _clinicAddressController.text =
        _profile?['clinicAddress']?.toString() ?? '';
    _consultationFeeController.text =
        _profile?['consultationFee']?.toString() ?? '';
    _bioController.text = _profile?['bio']?.toString() ?? '';

    setState(() {
      _isEditing = true;
    });
  }

  void _cancelEditing() {
    setState(() {
      _isEditing = false;
    });
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final updatedProfile = await DoctorProfileService.updateApprovedProfile(
        clinicName: _clinicNameController.text.trim(),
        clinicAddress: _clinicAddressController.text.trim(),
        consultationFee: double.parse(_consultationFeeController.text.trim()),
        bio: _bioController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        _profile = updatedProfile;
        _isEditing = false;
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Professional profile updated successfully.'),
          backgroundColor: Color(0xFF218653),
        ),
      );
    } on DioException catch (error) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      final message =
          error.response?.data?['message']?.toString() ??
          'Unable to update your profile.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, top: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: Color(0xFF202B3C),
        ),
      ),
    );
  }

  Widget _infoTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FD),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8EDF5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF7B8494),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF202B3C),
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _editableField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppColors.primary),
          filled: true,
          fillColor: const Color(0xFFF7F9FD),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE1E8F2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
      ),
    );
  }

  String? _validateFee(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your consultation fee.';
    }

    final fee = double.tryParse(value.trim());

    if (fee == null || !fee.isFinite || fee < 0) {
      return 'Enter a valid non-negative amount.';
    }

    return null;
  }

  Widget _buildEditForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Edit Clinic Information'),
          _editableField(
            label: 'Clinic Name',
            controller: _clinicNameController,
            icon: Icons.local_hospital_outlined,
          ),
          _editableField(
            label: 'Clinic Address',
            controller: _clinicAddressController,
            icon: Icons.location_on_outlined,
            maxLines: 3,
          ),
          _sectionTitle('Consultation Details'),
          _editableField(
            label: 'Consultation Fee (₹)',
            controller: _consultationFeeController,
            icon: Icons.currency_rupee_rounded,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: _validateFee,
          ),
          _editableField(
            label: 'Professional Bio',
            controller: _bioController,
            icon: Icons.description_outlined,
            maxLines: 5,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _isSaving ? null : _cancelEditing,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Save Changes'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfile() {
    final status = _value('verificationStatus', fallback: 'Unknown');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFFE5F0FF),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: const Color(0xFFD0E3FF),
                  child: Icon(
                    Icons.medical_services_rounded,
                    size: 43,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Dr. ${_doctorName?.trim().isNotEmpty == true ? _doctorName : 'Doctor'}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF16365C),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD9F2E4),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        size: 17,
                        color: Color(0xFF218653),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        status,
                        style: const TextStyle(
                          color: Color(0xFF218653),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          if (!_isEditing)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _startEditing,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit Profile'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),

          if (_isEditing) ...[
            Container(
              padding: const EdgeInsets.all(13),
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: const Color(0xFFE5F0FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: Color(0xFF2866A6)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'You can update clinic details, consultation fee, and bio. Your Approved status will be preserved.',
                      style: TextStyle(
                        color: Color(0xFF244B75),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _buildEditForm(),
          ] else ...[
            _sectionTitle('Professional Information'),
            _infoTile(
              icon: Icons.medical_information_outlined,
              label: 'Specialty',
              value: _value('specialty'),
            ),
            _infoTile(
              icon: Icons.school_outlined,
              label: 'Qualification',
              value: _value('qualification'),
            ),
            _infoTile(
              icon: Icons.badge_outlined,
              label: 'Medical License Number',
              value: _value('medicalLicenseNumber'),
            ),
            _infoTile(
              icon: Icons.work_history_outlined,
              label: 'Experience',
              value: '${_value('experienceYears', fallback: '0')} years',
            ),
            const SizedBox(height: 12),
            _sectionTitle('Clinic Information'),
            _infoTile(
              icon: Icons.local_hospital_outlined,
              label: 'Clinic Name',
              value: _value('clinicName'),
            ),
            _infoTile(
              icon: Icons.location_on_outlined,
              label: 'Clinic Address',
              value: _value('clinicAddress'),
            ),
            const SizedBox(height: 12),
            _sectionTitle('Consultation Details'),
            _infoTile(
              icon: Icons.currency_rupee_rounded,
              label: 'Consultation Fee',
              value: '₹${_value('consultationFee')}',
            ),
            _infoTile(
              icon: Icons.timer_outlined,
              label: 'Appointment Duration',
              value: '${_value('appointmentDurationMinutes')} minutes',
            ),
            _infoTile(
              icon: Icons.description_outlined,
              label: 'Professional Bio',
              value: _value('bio'),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: const Text(
          'My Professional Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.redAccent,
                      size: 45,
                    ),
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
            )
          : _buildProfile(),
    );
  }
}
