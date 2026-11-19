class PaymentOrderModel {
  final String orderId;
  final int amount;
  final String currency;
  final String keyId;
  final DateTime expiresAt;

  const PaymentOrderModel({
    required this.orderId,
    required this.amount,
    required this.currency,
    required this.keyId,
    required this.expiresAt,
  });

  factory PaymentOrderModel.fromJson(Map<String, dynamic> json) {
    return PaymentOrderModel(
      orderId: json['orderId']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      currency: json['currency']?.toString() ?? 'INR',
      keyId: json['keyId']?.toString() ?? '',
      expiresAt: DateTime.parse(json['expiresAt'].toString()).toLocal(),
    );
  }
}
