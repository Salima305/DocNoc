import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/refund_model.dart';
import '../services/admin_refund_service.dart';

class RefundManagementScreen extends StatefulWidget {
  const RefundManagementScreen({super.key});

  @override
  State<RefundManagementScreen> createState() => _RefundManagementScreenState();
}

class _RefundManagementScreenState extends State<RefundManagementScreen> {
  List<RefundModel> _refunds = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadRefunds();
  }

  Future<void> _loadRefunds() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final refunds = await AdminRefundService.getRefunds();

      if (!mounted) return;

      setState(() {
        _refunds = refunds;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _processRefund(RefundModel refund) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Process refund?'),
        content: Text(
          'Process a full refund of '
          '${refund.currency} ${refund.amount.toStringAsFixed(2)} '
          'for ${refund.patientName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1769E8),
              foregroundColor: Colors.white,
            ),
            child: const Text('Process refund'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await AdminRefundService.processRefund(refund.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Refund processed successfully'),
          backgroundColor: Color(0xFF238653),
        ),
      );

      await _loadRefunds();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Refund failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Pending':
        return const Color(0xFFE58A32);
      case 'Processing':
        return const Color(0xFF2878D8);
      case 'Processed':
        return const Color(0xFF238653);
      case 'Failed':
        return const Color(0xFFD64545);
      default:
        return Colors.grey;
    }
  }

  Widget _buildRefundCard(RefundModel refund) {
    final statusColor = _statusColor(refund.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE6ECF5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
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
              Expanded(
                child: Text(
                  refund.patientName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF172B4D),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  refund.status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 5),

          Text(
            refund.patientEmail,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: Color(0xFF1769E8),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                '${refund.currency} ${refund.amount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1769E8),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            refund.readableReason,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF52647D),
              fontWeight: FontWeight.w600,
            ),
          ),

          if (refund.gatewayRefundId != null) ...[
            const SizedBox(height: 8),
            Text(
              'Gateway ID: ${refund.gatewayRefundId}',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],

          if (refund.createdAt != null) ...[
            const SizedBox(height: 8),
            Text(
              'Created: ${refund.createdAt!.toLocal().toString().substring(0, 16)}',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],

          if (refund.canProcess) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _processRefund(refund),
                icon: const Icon(Icons.currency_exchange_rounded),
                label: const Text('Process full refund'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1769E8),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F8FF),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Refund Management',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _loadRefunds,
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_outlined,
                    size: 45,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 12),
                  const Text('Unable to load refunds'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _loadRefunds,
                    child: const Text('Try again'),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadRefunds,
              child: _refunds.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 150),
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 55,
                          color: Color(0xFF9AAAC0),
                        ),
                        SizedBox(height: 15),
                        Center(
                          child: Text(
                            'No refund records found',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
                      itemCount: _refunds.length,
                      itemBuilder: (context, index) =>
                          _buildRefundCard(_refunds[index]),
                    ),
            ),
    );
  }
}
