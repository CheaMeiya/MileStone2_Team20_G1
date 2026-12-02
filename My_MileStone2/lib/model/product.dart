
class Product {
  final String id;
  final String name;
  final category;
  final Price;
  final int minStock;
  int stock;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.Price,
    required this.stock,
    required this.minStock,
  });

  bool get isLowStock => stock < minStock;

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
