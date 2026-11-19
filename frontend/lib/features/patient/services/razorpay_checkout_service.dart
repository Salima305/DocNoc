import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../models/payment_order_model.dart';

class RazorpayCheckoutService {
  final Razorpay _razorpay = Razorpay();

  void openCheckout({
    required PaymentOrderModel order,
    required String doctorName,
    required Function(PaymentSuccessResponse) onSuccess,
    required Function(PaymentFailureResponse) onFailure,
    required Function(ExternalWalletResponse) onExternalWallet,
  }) {
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, onSuccess);

    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, onFailure);

    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, onExternalWallet);

    final options = {
      'key': order.keyId,
      'amount': order.amount,
      'currency': order.currency,
      'name': 'DocNoc',
      'description': 'Appointment with Dr. $doctorName',
      'order_id': order.orderId,
    };

    _razorpay.open(options);
  }

  void dispose() {
    _razorpay.clear();
  }
}
