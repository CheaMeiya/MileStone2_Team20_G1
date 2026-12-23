class Product {
  final String id;
  final String name;
  final String category;
  final double Price;

  /// Used only as a fallback when the product has no sales in the last 7 days.
  /// The normal low-stock calculation is based on recent sales, not this value.
  final int minStock;

  int stock;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.Price,
    required this.stock,
    this.minStock = 0,
  }) {
    if (stock < 0) {
      throw ArgumentError('Stock cannot be negative.');
    }
    if (minStock < 0) {
      throw ArgumentError('Minimum stock cannot be negative.');
    }
  }

  void reduceStock(int quantity) {
    if (quantity <= 0) {
      throw ArgumentError(
        'Quantity to reduce must be greater than zero.',
      );
    }

    if (quantity > stock) {
      throw ArgumentError(
        'Not enough stock for "$name". '
        'Available: $stock, requested: $quantity.',
      );
    }

    stock -= quantity;
  }

  void increaseStock(int quantity) {
    if (quantity <= 0) {
      throw ArgumentError(
        'Quantity to add must be greater than zero.',
      );
    }

    stock += quantity;
  }
}
