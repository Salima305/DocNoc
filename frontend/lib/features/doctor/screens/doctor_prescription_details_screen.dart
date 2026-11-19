import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../services/prescription_service.dart';

class DoctorPrescriptionDetailsScreen extends StatefulWidget {
  final String appointmentId;
  final String patientName;

  const DoctorPrescriptionDetailsScreen({
    super.key,
    required this.appointmentId,
    required this.patientName,
  });

  @override
  State<DoctorPrescriptionDetailsScreen> createState() =>
      _DoctorPrescriptionDetailsScreenState();
}

class _DoctorPrescriptionDetailsScreenState
    extends State<DoctorPrescriptionDetailsScreen> {
  late Future<Map<String, dynamic>> _prescriptionFuture;

  @override
  void initState() {
    super.initState();

    _prescriptionFuture = PrescriptionService.getPrescriptionByAppointment(
      widget.appointmentId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: const Text(
          'Prescription Details',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _prescriptionFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 45,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Unable to load prescription',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _prescriptionFuture =
                              PrescriptionService.getPrescriptionByAppointment(
                                widget.appointmentId,
                              );
                        });
                      },
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('Prescription not found'));
          }

          final prescription = snapshot.data!;
          final medicines = prescription['medicines'] as List? ?? [];

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              _buildPatientCard(),

              const SizedBox(height: 18),

              _buildSection(
                title: 'Diagnosis',
                icon: Icons.medical_information_outlined,
                backgroundColor: const Color(0xFFFFF0E8),
                iconColor: const Color(0xFFD98255),
                child: Text(
                  prescription['diagnosis']?.toString() ?? 'Not provided',
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: Color(0xFF51443E),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              _buildSection(
                title: 'Prescribed Medicines',
                icon: Icons.medication_outlined,
                backgroundColor: const Color(0xFFE9F7EF),
                iconColor: const Color(0xFF34845B),
                child: medicines.isEmpty
                    ? const Text('No medicines added.')
                    : Column(
                        children: medicines.asMap().entries.map((entry) {
                          final index = entry.key;
                          final medicine = Map<String, dynamic>.from(
                            entry.value as Map,
                          );

                          return _buildMedicineCard(index, medicine);
                        }).toList(),
                      ),
              ),

              const SizedBox(height: 16),

              _buildSection(
                title: 'General Instructions',
                icon: Icons.notes_rounded,
                backgroundColor: const Color(0xFFF0EDFF),
                iconColor: const Color(0xFF7965B5),
                child: Text(
                  prescription['instructions']?.toString().isNotEmpty == true
                      ? prescription['instructions'].toString()
                      : 'No additional instructions.',
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: Color(0xFF514A68),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPatientCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE5F0FF),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7FA8D8).withValues(alpha: 0.10),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 54,
            width: 54,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: Color(0xFF4B83C3),
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Patient Information',
                  style: TextStyle(
                    color: Color(0xFF6682A5),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  widget.patientName,
                  style: const TextStyle(
                    color: Color(0xFF294D78),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.verified_rounded, color: Color(0xFF4B83C3)),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Color backgroundColor,
    required Color iconColor,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 21),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF303D50),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildMedicineCard(int index, Map<String, dynamic> medicine) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F9F4),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFD8EDE0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 30,
                width: 30,
                decoration: BoxDecoration(
                  color: const Color(0xFFD9F0E2),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: Color(0xFF287B52),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  medicine['name']?.toString() ?? 'Medicine',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF315B45),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          _medicineDetail('Dosage', medicine['dosage']),
          _medicineDetail('Frequency', medicine['frequency']),
          _medicineDetail('Duration', medicine['duration']),
          _medicineDetail('Instructions', medicine['instructions']),
        ],
      ),
    );
  }

  Widget _medicineDetail(String label, dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF718477),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.toString(),
              style: const TextStyle(
                color: Color(0xFF3D5145),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
