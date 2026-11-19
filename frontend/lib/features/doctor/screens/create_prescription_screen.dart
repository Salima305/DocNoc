import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../services/prescription_service.dart';

class CreatePrescriptionScreen extends StatefulWidget {
  final String appointmentId;
  final String patientName;

  const CreatePrescriptionScreen({
    super.key,
    required this.appointmentId,
    required this.patientName,
  });

  @override
  State<CreatePrescriptionScreen> createState() =>
      _CreatePrescriptionScreenState();
}

class _CreatePrescriptionScreenState extends State<CreatePrescriptionScreen> {
  final _formKey = GlobalKey<FormState>();

  final _diagnosisController = TextEditingController();
  final _instructionsController = TextEditingController();

  final List<_MedicineFields> _medicines = [_MedicineFields()];

  bool _isSaving = false;

  @override
  void dispose() {
    _diagnosisController.dispose();
    _instructionsController.dispose();

    for (final medicine in _medicines) {
      medicine.dispose();
    }

    super.dispose();
  }

  void _addMedicine() {
    setState(() {
      _medicines.add(_MedicineFields());
    });
  }

  void _removeMedicine(int index) {
    if (_medicines.length == 1) return;

    setState(() {
      _medicines.removeAt(index).dispose();
    });
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  Future<void> _savePrescription() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final medicines = _medicines.map((medicine) {
      return {
        'name': medicine.name.text.trim(),
        'dosage': medicine.dosage.text.trim(),
        'frequency': medicine.frequency.text.trim(),
        'duration': medicine.duration.text.trim(),
        'instructions': medicine.instructions.text.trim(),
      };
    }).toList();

    try {
      await PrescriptionService.createPrescription(
        appointmentId: widget.appointmentId,
        diagnosis: _diagnosisController.text.trim(),
        medicines: medicines,
        instructions: _instructionsController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Prescription created successfully')),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not create prescription: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator ?? _validateRequired,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildMedicineCard(int index) {
    final medicine = _medicines[index];

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Medicine ${index + 1}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (_medicines.length > 1)
                  IconButton(
                    onPressed: () => _removeMedicine(index),
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _buildTextField(
              controller: medicine.name,
              label: 'Medicine name',
              hint: 'Enter medicine name',
            ),
            const SizedBox(height: 14),
            _buildTextField(
              controller: medicine.dosage,
              label: 'Dosage',
              hint: 'Example: 10 mg',
            ),
            const SizedBox(height: 14),
            _buildTextField(
              controller: medicine.frequency,
              label: 'Frequency',
              hint: 'Example: Once daily',
            ),
            const SizedBox(height: 14),
            _buildTextField(
              controller: medicine.duration,
              label: 'Duration',
              hint: 'Example: 5 days',
            ),
            const SizedBox(height: 14),
            _buildTextField(
              controller: medicine.instructions,
              label: 'Medicine instructions (optional)',
              hint: 'Example: Take after food',
              validator: (_) => null,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Create Prescription'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: const Color(0xFFE8F1FF),
                      child: Icon(
                        Icons.person_outline,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Patient',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                          Text(
                            widget.patientName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Diagnosis',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            _buildTextField(
              controller: _diagnosisController,
              label: 'Diagnosis',
              hint: 'Enter diagnosis',
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Medicines',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton.icon(
                  onPressed: _isSaving ? null : _addMedicine,
                  icon: const Icon(Icons.add),
                  label: const Text('Add medicine'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...List.generate(
              _medicines.length,
              (index) => _buildMedicineCard(index),
            ),
            const SizedBox(height: 12),
            const Text(
              'General Instructions',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            _buildTextField(
              controller: _instructionsController,
              label: 'Instructions (optional)',
              hint: 'Enter additional instructions',
              maxLines: 3,
              validator: (_) => null,
            ),
            const SizedBox(height: 28),
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _savePrescription,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_isSaving ? 'Saving...' : 'Save Prescription'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _MedicineFields {
  final name = TextEditingController();
  final dosage = TextEditingController();
  final frequency = TextEditingController();
  final duration = TextEditingController();
  final instructions = TextEditingController();

  void dispose() {
    name.dispose();
    dosage.dispose();
    frequency.dispose();
    duration.dispose();
    instructions.dispose();
  }
}
