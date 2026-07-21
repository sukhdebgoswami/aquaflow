import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order_request_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../services/order_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_chip.dart';
import 'order_detail_screen.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  late final OrderService _orderService;
  Future<List<OrderRequestModel>>? _future;
  String _statusFilter = '';

  final _filters = const [
    {'label': 'All', 'value': ''},
    {'label': 'Pending', 'value': 'pending'},
    {'label': 'Processing', 'value': 'accepted_processing'},
    {'label': 'Fulfilled', 'value': 'fulfilled'},
    {'label': 'Rejected', 'value': 'rejected'},
    {'label': 'Cancelled', 'value': 'cancelled'},
  ];

  @override
  void initState() {
    super.initState();
    final api = context.read<AuthProvider>().api;
    _orderService = OrderService(api);
    _load();
  }

  void _load() {
    setState(() => _future = _orderService.getOrderList(status: _statusFilter));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order History')),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final f = _filters[index];
                final selected = _statusFilter == f['value'];
                return ChoiceChip(
                  label: Text(f['label']!),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => _statusFilter = f['value']!);
                    _load();
                  },
                );
              },
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                _load();
                await _future;
              },
              child: FutureBuilder<List<OrderRequestModel>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    final message = snapshot.error is ApiException
                        ? (snapshot.error as ApiException).message
                        : 'Could not load your orders.';
                    return ListView(
                      children: [
                        const SizedBox(height: 60),
                        Center(child: Text(message, style: const TextStyle(color: AppColors.textMuted))),
                      ],
                    );
                  }

                  final orders = snapshot.data ?? [];
                  if (orders.isEmpty) {
                    return ListView(
                      children: const [
                        SizedBox(height: 40),
                        EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'No orders found',
                          message: 'Orders you place will show up here.',
                        ),
                      ],
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: orders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final o = orders[index];
                      return Card(
                        child: ListTile(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: o.id)),
                          ),
                          title: Text(o.orderNo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '${Formatters.dateShort(o.requestedDate)}\n${o.itemsSummary ?? ''}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          isThreeLine: (o.itemsSummary ?? '').isNotEmpty,
                          trailing: StatusChip(label: o.statusLabel, status: o.status),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
