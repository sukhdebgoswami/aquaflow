import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/dashboard_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../services/order_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/status_chip.dart';
import '../../widgets/stat_card.dart';
import '../chalan/chalan_detail_screen.dart';
import '../order/order_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final OrderService _orderService;
  Future<DashboardModel>? _future;

  @override
  void initState() {
    super.initState();
    final api = context.read<AuthProvider>().api;
    _orderService = OrderService(api);
    _load();
  }

  void _load() {
    setState(() => _future = _orderService.getDashboard());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AquaFlow')),
      body: RefreshIndicator(
        onRefresh: () async {
          _load();
          await _future;
        },
        child: FutureBuilder<DashboardModel>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              final message = snapshot.error is ApiException
                  ? (snapshot.error as ApiException).message
                  : 'Could not load your dashboard.';
              return ListView(
                children: [
                  const SizedBox(height: 80),
                  Icon(Icons.error_outline, size: 48, color: AppColors.textMuted.withOpacity(0.5)),
                  const SizedBox(height: 12),
                  Center(child: Text(message, style: const TextStyle(color: AppColors.textMuted))),
                  const SizedBox(height: 16),
                  Center(
                    child: TextButton(onPressed: _load, child: const Text('Try Again')),
                  ),
                ],
              );
            }

            final data = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, ${data.customerName}',
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        data.business.name,
                        style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                      ),
                      const SizedBox(height: 20),
                      const Text('Current Balance', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      const SizedBox(height: 4),
                      Text(
                        Formatters.money(data.currentBalance),
                        style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        data.currentBalance > 0 ? 'You owe the business' : 'You are all settled up',
                        style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'This Month Purchases',
                        value: Formatters.money(data.monthTotalPurchases),
                        icon: Icons.shopping_bag_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        label: 'Pending Requests',
                        value: '${data.pendingOrderRequests}',
                        icon: Icons.pending_actions_outlined,
                        color: AppColors.warning,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Recent Orders', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                if (data.recentOrders.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('No order requests yet.', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                  )
                else
                  ...data.recentOrders.map((o) => Card(
                        child: ListTile(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: o.id)),
                          ),
                          title: Text(o.orderNo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                          subtitle: Text(Formatters.dateShort(o.requestedDate), style: const TextStyle(fontSize: 12)),
                          trailing: StatusChip(label: o.statusLabel, status: o.status),
                        ),
                      )),
                const SizedBox(height: 24),
                const Text('Recent Chalans', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                if (data.recentChalans.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('No invoices yet.', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                  )
                else
                  ...data.recentChalans.map((c) => Card(
                        child: ListTile(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => ChalanDetailScreen(chalanId: c.id)),
                          ),
                          title: Text(c.chalanNo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                          subtitle: Text(Formatters.dateShort(c.chalanDate), style: const TextStyle(fontSize: 12)),
                          trailing: Text(
                            Formatters.money(c.subtotal),
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                        ),
                      )),
                const SizedBox(height: 24),
              ],
            );
          },
        ),
      ),
    );
  }
}
