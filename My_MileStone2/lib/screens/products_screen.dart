import 'package:flutter/material.dart';

import '../model/product.dart';
import '../services/sales_service.dart';
import '../widgets/product_tile.dart';

class ProductsScreen extends StatelessWidget {
  final List<Product> products;
  final List<StockAlert> alerts;

  final String search;
  final ValueChanged<String> onSearch;

  final VoidCallback onAdd;
  final ValueChanged<Product> onAddToCart;
  final ValueChanged<Product> onEdit;
  final ValueChanged<Product> onDelete;

  const ProductsScreen({
    super.key,
    required this.products,
    required this.alerts,
    required this.search,
    required this.onSearch,
    required this.onAdd,
    required this.onAddToCart,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {

    // Search products by name
    final filteredProducts = products.where((product) {
      return product.name.toLowerCase().contains(search.toLowerCase());
    }).toList();

    return Column(
      children: [

        // Page title and Add button
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Products',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF172B25),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${products.length} products in your catalog',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),

              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Add'),
              ),
            ],
          ),
        ),

        // Search field
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            onChanged: onSearch,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search products by name',
            ),
          ),
        ),

        const SizedBox(height: 8),

        // Product list
        Expanded(
          child: filteredProducts.isEmpty
              ? const Center(
                  child: Text('No products found'),
                )
              : ListView.builder(
                  itemCount: filteredProducts.length,
                  itemBuilder: (context, index) {

                    final product = filteredProducts[index];

                    // Find the stock alert for this product
                    final alert = alerts.firstWhere(
                      (a) => a.product.id == product.id,
                    );

                    return ProductTile(
                      product: product,
                      alert: alert,

                      // Add product to cart
                      onAddToCart: () {
                        onAddToCart(product);
                      },

                      // Edit product
                      onEdit: () {
                        onEdit(product);
                      },

                      // Delete product
                      onDelete: () {
                        onDelete(product);
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}