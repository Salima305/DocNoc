import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../models/doctor_model.dart';
import '../models/availability_model.dart';
import '../models/booking_reservation_model.dart';
import '../models/payment_order_model.dart';
import '../services/availability_service.dart';
import '../services/booking_service.dart';
import '../services/payment_service.dart';
import '../services/razorpay_checkout_service.dart';

import 'package:dio/dio.dart';

class AppointmentBookingScreen extends StatefulWidget {
  final DoctorModel doctor;

  const AppointmentBookingScreen({super.key, required this.doctor});

  @override
  State<AppointmentBookingScreen> createState() =>
      _AppointmentBookingScreenState();
}

class _AppointmentBookingScreenState extends State<AppointmentBookingScreen> {
  final RazorpayCheckoutService _checkoutService = RazorpayCheckoutService();

  List<AvailabilityModel> _slots = [];

  String? _selectedDate;
  String? _selectedSlotId;
  String? _errorMessage;

  BookingReservationModel? _reservation;
  PaymentSuccessResponse? _pendingPaymentResponse;

  bool _isLoading = true;
  bool _isBooking = false;

  @override
  void initState() {
    super.initState();
    _loadSlots();
  }

  @override
  void dispose() {
    _checkoutService.dispose();
    super.dispose();
  }

  Future<void> _loadSlots() async {
    try {
      final slots = await AvailabilityService.getAvailableSlots(
        doctorUserId: widget.doctor.userId,
      );

      if (!mounted) return;

      setState(() {
        _slots = slots;

        if (_slots.isNotEmpty) {
          _selectedDate = _dateKey(_slots.first.startTime);
        }

        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  String _dateKey(DateTime date) {
    return '${date.year}-${date.month}-${date.day}';
  }

  List<String> get _availableDates {
    return _slots.map((slot) => _dateKey(slot.startTime)).toSet().toList();
  }

  List<AvailabilityModel> get _selectedDateSlots {
    if (_selectedDate == null) return [];

    return _slots
        .where((slot) => _dateKey(slot.startTime) == _selectedDate)
        .toList();
  }

  String _formatDate(DateTime date) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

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

    return '${weekdays[date.weekday - 1]}, '
        '${date.day} ${months[date.month - 1]}';
  }

  String _formatTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _startBooking() async {
    if (_isBooking || _selectedSlotId == null) return;

    setState(() {
      _isBooking = true;
    });

    try {
      // If payment succeeded but verification failed,
      // retry verification using the original payment response.
      if (_pendingPaymentResponse != null) {
        await _verifyPayment(_pendingPaymentResponse!);
        return;
      }

      // Step 1: Reserve the selected availability slot.
      _reservation ??= await BookingService.reserveSlot(
        availabilityId: _selectedSlotId!,
      );

      if (!mounted) return;

      // Step 2: Create the Razorpay payment order.
      final order = await PaymentService.createOrder(
        reservationId: _reservation!.reservationId,
      );

      if (!mounted) return;

      // Step 3: Open Razorpay checkout.
      _checkoutService.openCheckout(
        order: order,
        doctorName: widget.doctor.name,
        onSuccess: _handlePaymentSuccess,
        onFailure: _handlePaymentFailure,
        onExternalWallet: _handleExternalWallet,
      );
    } catch (error) {
      if (error is DioException) {
        debugPrint(
          'FAILED API: ${error.requestOptions.method} ${error.requestOptions.path}',
        );
      } else {
        debugPrint('BOOKING ERROR: $error');
      }

      if (!mounted) return;

      setState(() {
        _isBooking = false;
      });

      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    if (!mounted) return;

    setState(() {
      _pendingPaymentResponse = response;
      _isBooking = true;
    });

    await _verifyPayment(response);
  }

  Future<void> _verifyPayment(PaymentSuccessResponse response) async {
    try {
      if (_reservation == null) {
        throw Exception('Booking reservation not found');
      }

      // Step 4: Ask the backend to verify the payment.
      final appointment = await PaymentService.verifyPayment(
        reservationId: _reservation!.reservationId,
        razorpayOrderId: response.orderId ?? '',
        razorpayPaymentId: response.paymentId ?? '',
        razorpaySignature: response.signature ?? '',
      );

      if (!mounted) return;

      setState(() {
        _isBooking = false;
        _pendingPaymentResponse = null;
        _reservation = null;
      });

      // Only show confirmation after backend verification.
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            icon: const Icon(Icons.check_circle, color: Colors.green, size: 55),
            title: const Text('Appointment Confirmed'),
            content: Text(
              'Your appointment with Dr. ${widget.doctor.name} '
              'has been confirmed successfully.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  Navigator.of(context).pop();
                },
                child: const Text('Done'),
              ),
            ],
          );
        },
      );

      debugPrint('Confirmed appointment: ${appointment['_id']}');
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isBooking = false;
      });

      _showMessage(
        'Payment received, but verification needs attention. '
        'Please retry verification. ${error.toString()}',
      );
    }
  }

  void _handlePaymentFailure(PaymentFailureResponse response) {
    if (!mounted) return;

    setState(() {
      _isBooking = false;
    });

    final message = response.message ?? 'Payment was unsuccessful';

    _showMessage(message);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (!mounted) return;

    _showMessage(
      'External wallet selected: ${response.walletName ?? 'Wallet'}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        title: const Text('Book Appointment'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
      ),
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF1565C0)),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _errorMessage = null;
                  });
                  _loadSlots();
                },
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (_slots.isEmpty) {
      return const Center(
        child: Text('No available appointment slots for this doctor.'),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Dr. ${widget.doctor.name}',
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          widget.doctor.specialty,
          style: const TextStyle(color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 24),
        const Text(
          'Select appointment date',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _availableDates.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final dateKey = _availableDates[index];

              final slot = _slots.firstWhere(
                (item) => _dateKey(item.startTime) == dateKey,
              );

              final selected = _selectedDate == dateKey;

              return ChoiceChip(
                label: Text(_formatDate(slot.startTime)),
                selected: selected,
                onSelected: _isBooking
                    ? null
                    : (_) {
                        setState(() {
                          _selectedDate = dateKey;
                          _selectedSlotId = null;
                        });
                      },
                selectedColor: const Color(0xFF1565C0),
                labelStyle: TextStyle(
                  color: selected ? Colors.white : const Color(0xFF334155),
                  fontWeight: FontWeight.w600,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Select available time',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _selectedDateSlots.map((slot) {
            final selected = _selectedSlotId == slot.id;

            return ChoiceChip(
              label: Text(_formatTime(slot.startTime)),
              selected: selected,
              onSelected: _isBooking
                  ? null
                  : (_) {
                      setState(() {
                        _selectedSlotId = slot.id;
                      });
                    },
              selectedColor: const Color(0xFF1565C0),
              labelStyle: TextStyle(
                color: selected ? Colors.white : const Color(0xFF334155),
                fontWeight: FontWeight.w600,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        if (_selectedSlotId != null) ...[
          Text(
            'Selected time: ${_formatTime(_selectedDateSlots.firstWhere((slot) => slot.id == _selectedSlotId).startTime)}',
            style: const TextStyle(
              color: Color(0xFF1565C0),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isBooking ? null : _startBooking,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isBooking
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      _pendingPaymentResponse != null
                          ? 'Retry Payment Verification'
                          : 'Continue to Payment',
                    ),
            ),
          ),
        ],
      ],
    );
  }
}
