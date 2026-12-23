import 'package:flutter/material.dart';

import '../model/product.dart';
import '../services/sales_service.dart';
import '../widgets/product_tile.dart';

class StockScreen extends StatelessWidget {
  final List<StockAlert> alerts;
  final ValueChanged<Product> onRestock;

  const StockScreen({
    super.key,
    required this.alerts,
    required this.onRestock,
  });

  @override
  Widget build(BuildContext context) {

    // Calculate total stock quantity
    int totalItems = 0;

    for (var alert in alerts) {
      totalItems += alert.product.stock;
    }

    return ListView(
      children: [

        // Page title
        const Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Stock',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'View and manage all products in your inventory.',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),

        // Inventory summary
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                '$totalItems total items across ${alerts.length} products',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),

        // Display all products in stock
        ...alerts.map((alert) {

          return ProductTile(
            product: alert.product,
            alert: alert,

            // Open restock process
            onRestock: () {
              onRestock(alert.product);
            },
          );
        }),
      ],
    );
  }
}