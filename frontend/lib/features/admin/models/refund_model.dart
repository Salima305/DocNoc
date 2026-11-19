class RefundModel {
  final String id;
  final String patientName;
  final String patientEmail;
  final double amount;
  final String currency;
  final String reason;
  final String status;
  final String? gatewayRefundId;
  final DateTime? processedAt;
  final DateTime? createdAt;
  final String reservationId;

  const RefundModel({
    required this.id,
    required this.patientName,
    required this.patientEmail,
    required this.amount,
    required this.currency,
    required this.reason,
    required this.status,
    required this.reservationId,
    this.gatewayRefundId,
    this.processedAt,
    this.createdAt,
  });

  factory RefundModel.fromJson(Map<String, dynamic> json) {
    final patient = json['patientId'] is Map
        ? Map<String, dynamic>.from(json['patientId'])
        : <String, dynamic>{};

    final reservation = json['bookingReservationId'] is Map
        ? Map<String, dynamic>.from(json['bookingReservationId'])
        : <String, dynamic>{};

    return RefundModel(
      id: json['_id']?.toString() ?? '',
      patientName: patient['name']?.toString() ?? 'Unknown patient',
      patientEmail: patient['email']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      currency: json['currency']?.toString() ?? 'INR',
      reason: json['reason']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Pending',
      reservationId:
          reservation['_id']?.toString() ??
          json['bookingReservationId']?.toString() ??
          '',
      gatewayRefundId: json['gatewayRefundId']?.toString(),
      processedAt: DateTime.tryParse(json['processedAt']?.toString() ?? ''),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
    );
  }

  String get readableReason {
    switch (reason) {
      case 'DOCTOR_CANCELLED':
        return 'Doctor cancelled';
      case 'HOSPITAL_CANCELLED':
        return 'Hospital cancelled';
      case 'APPOINTMENT_CONFIRMATION_FAILED':
        return 'Appointment confirmation failed';
      default:
        return reason.replaceAll('_', ' ');
    }
  }

  bool get canProcess => status == 'Pending';
}
