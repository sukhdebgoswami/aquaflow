import 'package:flutter/foundation.dart';
import '../models/order_item.dart';

class CartProvider extends ChangeNotifier {
  final List<OrderItem> _items = [];

  List<OrderItem> get items => List.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;
  int get itemCount => _items.length;

  double get totalWeightKg => _items.fold(0.0, (sum, item) => sum + item.weightKg);

  void addItem(OrderItem item) {
    _items.add(item);
    notifyListeners();
  }

  void removeAt(int index) {
    if (index < 0 || index >= _items.length) return;
    _items.removeAt(index);
    notifyListeners();
  }

  void updateWeight(int index, double weightKg) {
    if (index < 0 || index >= _items.length) return;
    _items[index] = _items[index].copyWith(weightKg: weightKg);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
