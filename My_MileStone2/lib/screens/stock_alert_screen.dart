import 'package:flutter/material.dart';

import '../model/product.dart';
import '../services/sales_service.dart';
import '../widgets/product_tile.dart';

class StockAlertScreen extends StatelessWidget {
  final List<StockAlert> alerts;
  final ValueChanged<Product> onRestock;

  const StockAlertScreen({
    super.key,
    required this.alerts,
    required this.onRestock,
  });

  @override
  Widget build(BuildContext context) {

    // Get products that need restocking
    final lowStockProducts = alerts.where((alert) {
      return alert.isLowStock;
    }).toList();

    return ListView(
      children: [

        // Page title
        const Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Stock Alerts',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Products that need restocking based on sales speed.',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),

        // Stock alert summary
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Row(
                    children: [
                      const Icon(
                        Icons.notifications_active_outlined,
                        color: Colors.deepOrange,
                        size: 30,
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Text(
                          '${lowStockProducts.length} products need restocking',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 10),

        // Display low-stock products
        if (lowStockProducts.isEmpty)

          const Padding(
            padding: EdgeInsets.all(25),
            child: Center(
              child: Text('Great! No low-stock products.'),
            ),
          )

        else

          ...lowStockProducts.map((alert) {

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