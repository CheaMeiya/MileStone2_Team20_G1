
import 'product.dart';

class SaleItem {
  final Product product;
  final int quantity;

  SaleItem({
    required this.product,
    required this.quantity,
  }) {
    if (quantity <= 0) {
      throw ArgumentError(
        'Quantity must be greater than zero.',
      );
    }
  }

  // Selling price
  double get price => product.Price;

  // Total price
  double get subtotal => price * quantity;
}
