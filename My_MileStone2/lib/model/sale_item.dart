import 'product.dart';

/// One line of a sale: a reference to a [Product] plus the quantity sold.
///
/// This is an "aggregation" relationship -- a SaleItem points at a Product
/// that exists independently in the catalog; it does not own or copy it.
class SaleItem {
  final Product product;
  final int quantity;
  final double unitPrice;

  SaleItem({
    required this.product,
    required this.quantity,
    required this.unitPrice,
  }) {
    if (quantity <= 0) {
      throw ArgumentError('SaleItem quantity must be greater than zero.');
    }
  }

  double get subtotal => unitPrice * quantity;

  @override
  String toString() =>
      '${product.name} x$quantity @ \$${unitPrice.toStringAsFixed(2)}';
}
