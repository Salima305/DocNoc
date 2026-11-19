import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/prescription_model.dart';
import '../services/prescription_service.dart';

class PatientPrescriptionsScreen extends StatefulWidget {
  const PatientPrescriptionsScreen({super.key});

  @override
  State<PatientPrescriptionsScreen> createState() =>
      _PatientPrescriptionsScreenState();
}

class _PatientPrescriptionsScreenState
    extends State<PatientPrescriptionsScreen> {
  late Future<List<PrescriptionModel>> _prescriptionsFuture;

  @override
  void initState() {
    super.initState();
    _loadPrescriptions();
  }

  void _loadPrescriptions() {
    _prescriptionsFuture = PrescriptionService.getMyPrescriptions();
  }

  Future<void> _refreshPrescriptions() async {
    final future = PrescriptionService.getMyPrescriptions();

    setState(() {
      _prescriptionsFuture = future;
    });

    await future;
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'My Prescriptions',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshPrescriptions,
          child: FutureBuilder<List<PrescriptionModel>>(
            future: _prescriptionsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return _buildErrorState();
              }

              final prescriptions = snapshot.data ?? [];

              if (prescriptions.isEmpty) {
                return _buildEmptyState();
              }

              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(18),
                children: [
                  _buildHeader(prescriptions.length),
                  const SizedBox(height: 25),

                  const Text(
                    'Your medical records',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'Prescriptions shared by your doctors.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 18),

                  ...prescriptions.map(
                    (prescription) => _PrescriptionCard(
                      prescription: prescription,
                      formattedDate: _formatDate(prescription.createdAt),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(int count) {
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
                  Icons.medication_liquid_rounded,
                  color: Color(0xFF315B91),
                  size: 30,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$count ${count == 1 ? 'Prescription' : 'Prescriptions'}',
                  style: const TextStyle(
                    color: Color(0xFF315B91),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          const Text(
            'Your health records and prescriptions.',
            style: TextStyle(
              fontSize: 24,
              height: 1.3,
              fontWeight: FontWeight.bold,
              color: Color(0xFF16365C),
            ),
          ),

          const SizedBox(height: 9),

          const Text(
            'Keep track of your medicines and follow '
            'your doctor’s instructions.',
            style: TextStyle(
              color: Color(0xFF49698D),
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(22),
      children: [
        const SizedBox(height: 65),

        Container(
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5EE),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.medical_information_outlined,
            size: 65,
            color: Color(0xFF287B52),
          ),
        ),

        const SizedBox(height: 25),

        const Center(
          child: Text(
            'No prescriptions yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),

        const SizedBox(height: 10),

        const Text(
          'Once your doctor completes your appointment '
          'and shares a prescription, it will appear here.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            height: 1.6,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(25),
      children: [
        const SizedBox(height: 100),
        const Icon(Icons.cloud_off_rounded, size: 60, color: Color(0xFFB76A2D)),
        const SizedBox(height: 18),
        const Center(
          child: Text(
            'Unable to load prescriptions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            'Please check your connection and try again.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: ElevatedButton.icon(
            onPressed: () {
              setState(_loadPrescriptions);
            },
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try again'),
          ),
        ),
      ],
    );
  }
}

class _PrescriptionCard extends StatelessWidget {
  final PrescriptionModel prescription;
  final String formattedDate;

  const _PrescriptionCard({
    required this.prescription,
    required this.formattedDate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5ECF7)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF193B70).withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Diagnosis section
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF2ECFA),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 21,
                  backgroundColor: Color(0xFFE5D8F3),
                  child: Icon(
                    Icons.health_and_safety_outlined,
                    color: Color(0xFF795B98),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'DIAGNOSIS',
                        style: TextStyle(
                          fontSize: 10,
                          letterSpacing: 1,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF795B98),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        prescription.diagnosis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF49365F),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 17),

          // Doctor details
          Row(
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundColor: Color(0xFFE8F1FF),
                child: Icon(
                  Icons.person_outline_rounded,
                  color: Color(0xFF315B91),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      prescription.doctorName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      formattedDate,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.verified_outlined,
                color: Color(0xFF287B52),
                size: 21,
              ),
            ],
          ),

          const SizedBox(height: 18),
          const Divider(color: Color(0xFFEDF1F7)),
          const SizedBox(height: 13),

          const Row(
            children: [
              Icon(
                Icons.medication_outlined,
                color: Color(0xFF287B52),
                size: 21,
              ),
              SizedBox(width: 9),
              Text(
                'Prescribed medicines',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          ...prescription.medicines.map(
            (medicine) => Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 11),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF5EF),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: const Color(0xFFD8EBDD)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    medicine.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF245D43),
                    ),
                  ),
                  const SizedBox(height: 10),

                  _MedicineDetail(label: 'Dosage', value: medicine.dosage),
                  _MedicineDetail(
                    label: 'Frequency',
                    value: medicine.frequency,
                  ),
                  _MedicineDetail(label: 'Duration', value: medicine.duration),

                  if (medicine.instructions.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      medicine.instructions,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF496D59),
                        height: 1.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          if (prescription.instructions.isNotEmpty) ...[
            const SizedBox(height: 5),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1E6),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: Color(0xFFB76A2D),
                        size: 19,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Doctor’s instructions',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF995A2B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Text(
                    prescription.instructions,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: Color(0xFF795333),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MedicineDetail extends StatelessWidget {
  final String label;
  final String value;

  const _MedicineDetail({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: Color(0xFF527E68)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF315B45),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
