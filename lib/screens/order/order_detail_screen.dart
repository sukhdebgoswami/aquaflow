import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order_request_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../services/order_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/status_chip.dart';
import '../chalan/chalan_detail_screen.dart';

class OrderDetailScreen extends StatefulWidget {
  final int orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late final OrderService _orderService;
  Future<Map<String, dynamic>>? _future;
  bool _cancelling = false;

  @override
  void initState() {
    super.initState();
    final api = context.read<AuthProvider>().api;
    _orderService = OrderService(api);
    _load();
  }

  void _load() {
    setState(() => _future = _orderService.getOrderDetail(widget.orderId));
  }

  Future<void> _cancelOrder() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel this order?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Yes, Cancel')),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _cancelling = true);
    try {
      await _orderService.cancelOrder(widget.orderId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order cancelled.')));
      _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message), backgroundColor: AppColors.danger));
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            final message = snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : 'Could not load this order.';
            return Center(child: Text(message, style: const TextStyle(color: AppColors.textMuted)));
          }

          final order = OrderRequestModel.fromJson((snapshot.data!['order'] as Map).cast<String, dynamic>());
          final items = ((snapshot.data!['items'] as List?) ?? [])
              .map((e) => OrderRequestItemModel.fromJson((e as Map).cast<String, dynamic>()))
              .toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(order.orderNo, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                          StatusChip(label: order.statusLabel, status: order.status),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('Requested on ${Formatters.dateShort(order.requestedDate)}',
                          style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
                      if ((order.note ?? '').isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text('Note: ${order.note}', style: const TextStyle(fontSize: 12.5)),
                      ],
                      if (order.status == 'rejected' && (order.rejectionReason ?? '').isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text('Reason: ${order.rejectionReason}',
                            style: const TextStyle(fontSize: 12.5, color: AppColors.danger)),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Items Requested', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ...items.map((it) => Card(
                    child: ListTile(
                      title: Text(
                        (it.sizeLabel ?? '').isNotEmpty ? '${it.fishNameSnapshot} (${it.sizeLabel})' : it.fishNameSnapshot,
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${it.weightKg} Kg${it.indicativeRate != null ? ' · approx ₹${it.indicativeRate}/Kg' : ''}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  )),
              if (order.chalanId != null) ...[
                const SizedBox(height: 16),
                const Text('Generated Invoice', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ChalanDetailScreen(chalanId: order.chalanId!)),
                    ),
                    title: Text(order.chalanNo ?? '', style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      'Net due: ${Formatters.money(order.chalanNetDue ?? 0)}',
                      style: const TextStyle(fontSize: 12.5),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                ),
              ],
              if (order.status == 'pending') ...[
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: _cancelling ? null : _cancelOrder,
                  icon: const Icon(Icons.close, color: AppColors.danger),
                  label: Text(_cancelling ? 'Cancelling...' : 'Cancel Order', style: const TextStyle(color: AppColors.danger)),
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.danger)),
                ),
              ],
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}
