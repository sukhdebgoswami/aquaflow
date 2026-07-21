import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/chalan_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../services/order_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/status_chip.dart';

class ChalanDetailScreen extends StatefulWidget {
  final int chalanId;
  const ChalanDetailScreen({super.key, required this.chalanId});

  @override
  State<ChalanDetailScreen> createState() => _ChalanDetailScreenState();
}

class _ChalanDetailScreenState extends State<ChalanDetailScreen> {
  late final OrderService _orderService;
  Future<Map<String, dynamic>>? _future;

  @override
  void initState() {
    super.initState();
    final api = context.read<AuthProvider>().api;
    _orderService = OrderService(api);
    _future = _orderService.getChalanDetail(widget.chalanId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Invoice Details')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            final message = snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : 'Could not load this invoice.';
            return Center(child: Text(message, style: const TextStyle(color: AppColors.textMuted)));
          }

          final chalan = ChalanModel.fromJson((snapshot.data!['chalan'] as Map).cast<String, dynamic>());
          final items = ((snapshot.data!['items'] as List?) ?? [])
              .map((e) => ChalanItemModel.fromJson((e as Map).cast<String, dynamic>()))
              .toList();
          final totalWeight = (snapshot.data!['total_weight'] as num?)?.toDouble() ?? 0;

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
                          Text(chalan.chalanNo, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                          StatusChip(label: chalan.statusLabel, status: chalan.status),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('Date: ${Formatters.dateShort(chalan.chalanDate)}',
                          style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
                      Text('Total weight: $totalWeight Kg',
                          style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Items', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ...items.map((it) => Card(
                    child: ListTile(
                      title: Text(
                        (it.sizeLabel ?? '').isNotEmpty ? '${it.fishNameSnapshot} (${it.sizeLabel})' : it.fishNameSnapshot,
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text('${it.weightKg} Kg @ ${Formatters.money(it.rate)}/Kg', style: const TextStyle(fontSize: 12)),
                      trailing: Text(Formatters.money(it.lineTotal), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    ),
                  )),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _SummaryRow(label: 'Subtotal', value: chalan.subtotal),
                      _SummaryRow(label: 'Previous Due', value: chalan.preDueSnapshot),
                      _SummaryRow(label: 'Cash Paid', value: -chalan.cashPaid, isNegative: true),
                      const Divider(height: 20),
                      _SummaryRow(label: 'Net Due', value: chalan.netDue, bold: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final double value;
  final bool bold;
  final bool isNegative;

  const _SummaryRow({required this.label, required this.value, this.bold = false, this.isNegative = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: bold ? 14 : 13, fontWeight: bold ? FontWeight.w800 : FontWeight.w500)),
          Text(
            Formatters.money(value.abs()).replaceFirst('₹', isNegative ? '- ₹' : '₹'),
            style: TextStyle(
              fontSize: bold ? 15 : 13,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: bold ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
