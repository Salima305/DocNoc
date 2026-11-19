class BookingReservationModel {
  final String reservationId;
  final String availabilityId;
  final double amount;
  final String currency;
  final String paymentStatus;
  final DateTime expiresAt;

  const BookingReservationModel({
    required this.reservationId,
    required this.availabilityId,
    required this.amount,
    required this.currency,
    required this.paymentStatus,
    required this.expiresAt,
  });

  factory BookingReservationModel.fromJson(Map<String, dynamic> json) {
    return BookingReservationModel(
      reservationId: json['reservationId']?.toString() ?? '',
      availabilityId: json['availabilityId']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      currency: json['currency']?.toString() ?? 'INR',
      paymentStatus: json['paymentStatus']?.toString() ?? 'Pending',
      expiresAt: DateTime.parse(json['expiresAt'].toString()).toLocal(),
    );
  }
}
