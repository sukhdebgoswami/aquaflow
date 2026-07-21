import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../services/report_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/empty_state.dart';

class LedgerScreen extends StatefulWidget {
  const LedgerScreen({super.key});

  @override
  State<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends State<LedgerScreen> {
  late final ReportService _reportService;
  Future<LedgerResult>? _future;
  DateTimeRange? _range;

  @override
  void initState() {
    super.initState();
    final api = context.read<AuthProvider>().api;
    _reportService = ReportService(api);
    _load();
  }

  void _load() {
    setState(() {
      _future = _reportService.getLedger(
        from: _range != null ? Formatters.dateIso(_range!.start) : null,
        to: _range != null ? Formatters.dateIso(_range!.end) : null,
      );
    });
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 3),
      lastDate: now,
      initialDateRange: _range,
    );
    if (picked != null) {
      setState(() => _range = picked);
      _load();
    }
  }

  void _clearRange() {
    setState(() => _range = null);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Financial Statement'),
        actions: [
          IconButton(icon: const Icon(Icons.date_range_outlined), onPressed: _pickRange),
          if (_range != null) IconButton(icon: const Icon(Icons.clear), onPressed: _clearRange),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _load();
          await _future;
        },
        child: FutureBuilder<LedgerResult>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              final message = snapshot.error is ApiException
                  ? (snapshot.error as ApiException).message
                  : 'Could not load your statement.';
              return ListView(
                children: [
                  const SizedBox(height: 60),
                  Center(child: Text(message, style: const TextStyle(color: AppColors.textMuted))),
                ],
              );
            }

            final result = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Current Balance', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      const SizedBox(height: 4),
                      Text(
                        Formatters.money(result.summary.currentBalance),
                        style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _MiniStat(label: 'Total Purchases', value: result.summary.totalDebit),
                          ),
                          Container(width: 1, height: 32, color: Colors.white24),
                          Expanded(
                            child: _MiniStat(label: 'Total Paid', value: result.summary.totalCredit),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (result.entries.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: EmptyState(
                      icon: Icons.receipt_outlined,
                      title: 'No transactions yet',
                      message: 'Your purchases and payments will appear here.',
                    ),
                  )
                else
                  ...result.entries.map((e) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text(
                            e.description ?? e.refType,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                          ),
                          subtitle: Text(Formatters.dateShort(e.entryDate), style: const TextStyle(fontSize: 12)),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                e.debit > 0 ? '+ ${Formatters.money(e.debit)}' : '- ${Formatters.money(e.credit)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: e.debit > 0 ? AppColors.danger : AppColors.accent,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Bal: ${Formatters.money(e.runningBalance)}',
                                style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                              ),
                            ],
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

class _MiniStat extends StatelessWidget {
  final String label;
  final double value;
  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
        const SizedBox(height: 2),
        Text(
          Formatters.money(value),
          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
