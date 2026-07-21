import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/fish_variety_model.dart';
import '../../models/order_item.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../services/api_service.dart';
import '../../services/order_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/primary_button.dart';

class NewOrderScreen extends StatefulWidget {
  const NewOrderScreen({super.key});

  @override
  State<NewOrderScreen> createState() => _NewOrderScreenState();
}

class _NewOrderScreenState extends State<NewOrderScreen> {
  late final OrderService _orderService;
  Future<List<FishVarietyModel>>? _varietiesFuture;
  final _noteController = TextEditingController();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final api = context.read<AuthProvider>().api;
    _orderService = OrderService(api);
    _varietiesFuture = _orderService.getFishVarieties();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _openAddItemSheet(List<FishVarietyModel> varieties) async {
    final result = await showModalBottomSheet<OrderItem>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _AddItemSheet(varieties: varieties),
    );
    if (result != null && mounted) {
      context.read<CartProvider>().addItem(result);
    }
  }

  Future<void> _submitOrder() async {
    final cart = context.read<CartProvider>();
    if (cart.isEmpty) return;

    setState(() => _submitting = true);
    try {
      final data = await _orderService.createOrder(
        items: cart.items,
        requestedDate: Formatters.todayIso(),
        note: _noteController.text.trim(),
      );
      cart.clear();
      _noteController.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data['message']?.toString() ?? 'Order submitted!')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message), backgroundColor: AppColors.danger));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not submit the order.'), backgroundColor: AppColors.danger),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('New Order')),
      body: FutureBuilder<List<FishVarietyModel>>(
        future: _varietiesFuture,
        builder: (context, snapshot) {
          final varieties = snapshot.data ?? [];

          return Column(
            children: [
              Expanded(
                child: cart.isEmpty
                    ? const EmptyState(
                        icon: Icons.set_meal_outlined,
                        title: 'Your order is empty',
                        message: 'Tap "Add Fish Item" below to start building your order.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: cart.items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = cart.items[index];
                          return Card(
                            child: ListTile(
                              title: Text(
                                item.sizeLabel != null && item.sizeLabel!.isNotEmpty
                                    ? '${item.fishName} (${item.sizeLabel})'
                                    : item.fishName,
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                              ),
                              subtitle: Text(
                                '${item.weightKg} Kg'
                                '${item.indicativeRate != null ? ' · approx ₹${item.indicativeRate}/Kg' : ''}',
                                style: const TextStyle(fontSize: 12.5),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                                onPressed: () => context.read<CartProvider>().removeAt(index),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!cart.isEmpty) ...[
                        TextField(
                          controller: _noteController,
                          decoration: const InputDecoration(
                            labelText: 'Note for the business (optional)',
                            isDense: true,
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 10),
                      ],
                      OutlinedButton.icon(
                        onPressed: () => _openAddItemSheet(varieties),
                        icon: const Icon(Icons.add),
                        label: const Text('Add Fish Item'),
                      ),
                      if (!cart.isEmpty) ...[
                        const SizedBox(height: 10),
                        PrimaryButton(
                          label: 'Submit Order (${cart.itemCount} item${cart.itemCount > 1 ? 's' : ''})',
                          onPressed: _submitOrder,
                          loading: _submitting,
                          icon: Icons.send_outlined,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AddItemSheet extends StatefulWidget {
  final List<FishVarietyModel> varieties;
  const _AddItemSheet({required this.varieties});

  @override
  State<_AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends State<_AddItemSheet> {
  final _formKey = GlobalKey<FormState>();
  FishVarietyModel? _selectedVariety;
  final _customNameController = TextEditingController();
  final _sizeController = TextEditingController();
  final _weightController = TextEditingController();
  final _rateController = TextEditingController();

  @override
  void dispose() {
    _customNameController.dispose();
    _sizeController.dispose();
    _weightController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final fishName = _selectedVariety?.nameEn ?? _customNameController.text.trim();
    final weight = double.tryParse(_weightController.text.trim()) ?? 0;
    final rate = double.tryParse(_rateController.text.trim());

    final item = OrderItem(
      fishVarietyId: _selectedVariety?.id,
      fishName: fishName,
      sizeLabel: _sizeController.text.trim().isNotEmpty ? _sizeController.text.trim() : null,
      weightKg: weight,
      indicativeRate: rate,
    );
    Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Add Fish Item', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              if (widget.varieties.isNotEmpty) ...[
                DropdownButtonFormField<FishVarietyModel>(
                  value: _selectedVariety,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Fish Variety'),
                  items: [
                    const DropdownMenuItem<FishVarietyModel>(value: null, child: Text('Other / not listed')),
                    ...widget.varieties.map(
                      (v) => DropdownMenuItem(value: v, child: Text(v.nameEn)),
                    ),
                  ],
                  onChanged: (v) {
                    setState(() {
                      _selectedVariety = v;
                      if (v != null && v.defaultRate > 0) {
                        _rateController.text = v.defaultRate.toString();
                      }
                    });
                  },
                ),
                const SizedBox(height: 12),
              ],
              if (_selectedVariety == null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: _customNameController,
                    decoration: const InputDecoration(labelText: 'Fish Name'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a fish name' : null,
                  ),
                ),
              TextFormField(
                controller: _sizeController,
                decoration: const InputDecoration(labelText: 'Size (optional, e.g. Large / 500g+)'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Weight (Kg)'),
                      validator: (v) {
                        final parsed = double.tryParse(v?.trim() ?? '');
                        if (parsed == null || parsed <= 0) return 'Enter a valid weight';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _rateController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Approx. Rate/Kg (optional)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              PrimaryButton(label: 'Add to Order', onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
