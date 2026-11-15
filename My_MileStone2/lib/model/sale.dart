import 'sale_item.dart';

/// A completed transaction.
///
/// This is a "composition" relationship -- the [SaleItem]s in [items]
/// belong to this Sale and have no independent existence outside it
/// (unlike the Products they reference, which do).
class Sale {
  final String id;
  final DateTime dateTime;
  final List<SaleItem> items;
  final double discountPercent;

  Sale({
    required this.id,
    required this.dateTime,
    required this.items,
    this.discountPercent = 0,
  }) {
    if (items.isEmpty) {
      throw StateError('A sale must contain at least one item.');
    }
    if (discountPercent < 0 || discountPercent > 100) {
      throw ArgumentError('Discount percent must be between 0 and 100.');
    }
  }

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.subtotal);

  double get discountAmount => subtotal * (discountPercent / 100);

  double get total => subtotal - discountAmount;

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  /// Profit = revenue minus cost price for every unit sold, minus discount.
  double get profit =>
      items.fold(
        0.0,
        (sum, item) =>
            sum + (item.unitPrice - item.product.costPrice) * item.quantity,
      ) -
      discountAmount;

  @override
  String toString() => 'Sale($id, total: \$${total.toStringAsFixed(2)})';
}
