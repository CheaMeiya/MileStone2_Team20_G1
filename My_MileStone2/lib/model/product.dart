/// A product sold in the shop.
///
/// Products are independent entities: they exist in the catalog whether
/// or not any sale currently references them (an "aggregation" root).
class Product {
  final String id;
  String name;
  String barcode;
  String category;
  double costPrice;
  double sellPrice;
  int stock;
  int minStock;

  Product({
    required this.id,
    required this.name,
    required this.barcode,
    required this.category,
    required this.costPrice,
    required this.sellPrice,
    required this.stock,
    required this.minStock,
  });

  /// True once stock has dropped below the reorder threshold.
  bool get isLowStock => stock < minStock;

  /// Removes [quantity] units after a sale.
  /// Throws if the quantity is invalid or exceeds what's on hand.
  void reduceStock(int quantity) {
    if (quantity <= 0) {
      throw ArgumentError('Quantity to reduce must be greater than zero.');
    }
    if (quantity > stock) {
      throw StateError(
        'Not enough stock for "$name". Available: $stock, requested: $quantity.',
      );
    }
    stock -= quantity;
  }

  /// Adds [quantity] units after a restock delivery.
  void increaseStock(int quantity) {
    if (quantity <= 0) {
      throw ArgumentError('Quantity to add must be greater than zero.');
    }
    stock += quantity;
  }

  @override
  String toString() => 'Product($name, stock: $stock)';
}
