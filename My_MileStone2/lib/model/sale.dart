import 'sale_item.dart';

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
      throw ArgumentError(
        'Discount must be between 0 and 100.',
      );
    }
  }

  // Calculate subtotal
double get subtotal {
  double total = 0.00;

  for (SaleItem item in items) {
    total += item.subtotal;
  }

  return total;
}

  // Calculate discount
  double get discountAmount {
    return subtotal * (discountPercent / 100);
  }

  // Calculate final total
  double get total {
    return subtotal - discountAmount;
  }
}
