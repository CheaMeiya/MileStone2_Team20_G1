
import 'package:flutter/material.dart';
import '../services/sales_service.dart';

class ReportsScreen extends StatelessWidget {
  final SalesService sales;

  const ReportsScreen({super.key, required this.sales});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final report = sales.calculateDailyReport(now);

    // Get today's transactions
    final todaySales = sales.allSales.where((sale) {
      return sale.dateTime.year == now.year &&
          sale.dateTime.month == now.month &&
          sale.dateTime.day == now.day;
    }).toList().reversed.toList();

    // Calculate sales and discounts
    double grossSales = 0;
    double discounts = 0;

    for (final sale in todaySales) {
      grossSales += sale.subtotal;
      discounts += sale.discountAmount;
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        const Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'Reports',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
        ),

        // Today's sales
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("TODAY'S SALES"),
                const SizedBox(height: 8),
                Text(
                  '\$${report.totalSales.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF176B5B),
                  ),
                ),
                const Divider(),
                reportRow('Gross sales', '\$${grossSales.toStringAsFixed(2)}'),
                reportRow('Discounts', '\$${discounts.toStringAsFixed(2)}'),
                reportRow('Transactions', '${report.transactionCount}'),
              ],
            ),
          ),
        ),

        // Product sales
        const Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'Product Sales (Last 7 Days)',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),

        ...sales.getStockAlerts().map((alert) {
          return ListTile(
            title: Text(alert.product.name),
            subtitle: Text(
              '${alert.unitsSoldLast7Days} sold • '
              '${alert.averageDailySales.toStringAsFixed(1)} per day',
            ),
            trailing: Text('Stock: ${alert.product.stock}'),
          );
        }),

        // Recent transactions
        const Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'Recent Transactions',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),

        if (todaySales.isEmpty)
          const Center(child: Text('No sales recorded today.')),

        ...todaySales.map((sale) {
          return ListTile(
            leading: const Icon(Icons.receipt_long),
            title: Text(sale.id),
            subtitle: Text(
              TimeOfDay.fromDateTime(sale.dateTime).format(context),
            ),
            trailing: Text(
              '\$${sale.total.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          );
        }),
      ],
    );
  }
}

// Display one report row
Widget reportRow(String title, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title),
        Text(value),
      ],
    ),
  );
}
