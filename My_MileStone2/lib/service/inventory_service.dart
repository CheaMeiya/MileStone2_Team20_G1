import '../model/product.dart';

class ProductNotFoundException implements Exception {
  final String message;
  ProductNotFoundException(this.message);
  @override
  String toString() => 'ProductNotFoundException: $message';
}

/// Business operations for managing the product catalog.
class InventoryService {
  final List<Product> _products = [];

  List<Product> get allProducts => List.unmodifiable(_products);

  void addProduct(Product product) {
    final exists = _products.any((p) => p.id == product.id);
    if (exists) {
      throw ArgumentError('A product with id "${product.id}" already exists.');
    }
    _products.add(product);
  }

  void removeProduct(String productId) {
    _products.removeWhere((p) => p.id == productId);
  }

  Product findById(String productId) {
    return _products.firstWhere(
      (p) => p.id == productId,
      orElse: () =>
          throw ProductNotFoundException('No product with id "$productId".'),
    );
  }

  List<Product> searchByName(String query) {
    final lower = query.toLowerCase();
    return _products.where((p) => p.name.toLowerCase().contains(lower)).toList();
  }

  /// Returns every product currently below its reorder threshold.
  List<Product> getLowStockProducts() {
    return _products.where((p) => p.isLowStock).toList();
  }

  /// Business rule: the quantity arriving must be a positive number.
  void restockProduct(String productId, int quantity) {
    if (quantity <= 0) {
      throw ArgumentError('Restock quantity must be greater than zero.');
    }
    final product = findById(productId);
    product.increaseStock(quantity);
  }
}
