import '../model/product.dart';

class ProductNotFoundException implements Exception {
  final String message;

  ProductNotFoundException(this.message);

  @override
  String toString() {
    return message;
  }
}

class InventoryService {
  final List<Product> products = [];

  // Add product
  void addProduct(Product product) {
    for (Product item in products) {
      if (item.id == product.id) {
        throw Exception('Product ID already exists');
      }

      if (item.name.toLowerCase() == product.name.toLowerCase()) {
        throw Exception('Product name already exists');
      }
    }

    products.add(product);
  }

  // Remove product by ID
  void removeProduct(String productId) {
    Product? product = _findProductOrNull(productId);

    if (product == null) {
      throw ProductNotFoundException('$productId not found');
    }

    products.remove(product);
  }

  // Update product by ID
  void updateProduct({
    required String productId,
    required Product updatedProduct,
  }) {
    Product? product = _findProductOrNull(productId);

    if (product == null) {
      throw ProductNotFoundException('$productId not found');
    }

    int index = products.indexOf(product);
    products[index] = updatedProduct;
  }

  // Find product by ID
  Product? _findProductOrNull(String productId) {
    for (Product product in products) {
      if (product.id == productId) {
        return product;
      }
    }

    return null;
  }

  // Public method to find product by ID
  Product findById(String productId) {
    Product? product = _findProductOrNull(productId);

    if (product == null) {
      throw ProductNotFoundException('$productId not found');
    }

    return product;
  }

  // Find product by name
  Product findByName(String productName) {
    for (Product product in products) {
      if (product.name.toLowerCase() ==
          productName.toLowerCase()) {
        return product;
      }
    }

    throw ProductNotFoundException('$productName not found');
  }

  // Search products by name
  List<Product> searchByName(String query) {
    return products.where((product) {
      return product.name.toLowerCase().contains(
        query.toLowerCase(),
      );
    }).toList();
  }

  // Restock product by ID
  void restockProduct(String productId, int quantity) {
    if (quantity <= 0) {
      throw ArgumentError(
        'Quantity must be greater than zero',
      );
    }

    Product product = findById(productId);
    product.increaseStock(quantity);
  }

  // Dynamic low-stock products are calculated by SalesService because it
  // needs the sales history for each product. See SalesService.getLowStockProducts().

}
