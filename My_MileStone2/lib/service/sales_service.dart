import '../model/product.dart';
import '../model/sale.dart';
import '../model/sale_item.dart';
import 'inventory_service.dart';

// Error when stock is insufficient
class InsufficientStockException implements Exception {
  final String message;

  InsufficientStockException(this.message);

  @override
  String toString() {
    return message;
  }
}

// Daily report
class DailyReport {
  final DateTime date;
  final int transactionCount;
  final double totalSales;

  DailyReport({
    required this.date,
    required this.transactionCount,
    required this.totalSales,
  });
}

class SalesService {
  final InventoryService inventoryService;
  final List<Sale> _sales = [];

  int _nextSaleId = 1;

  SalesService(this.inventoryService);

  // Get all sales
  List<Sale> get allSales {
    return _sales;
  }

  // Process a sale using product ID and quantity
  Sale processSale(
    Map<String, int> cart, {
    double discountPercent = 0,
  }) {
    // Check empty cart
    if (cart.isEmpty) {
      throw ArgumentError('Cart is empty');
    }

    // Check discount
    if (discountPercent < 0 || discountPercent > 100) {
      throw ArgumentError(
        'Discount must be between 0 and 100',
      );
    }

    // Check all products and quantities before reducing stock
    for (var entry in cart.entries) {
      Product product = inventoryService.findById(entry.key);
      int quantity = entry.value;

      if (quantity <= 0) {
        throw ArgumentError(
          'Quantity must be greater than zero',
        );
      }

      if (quantity > product.stock) {
        throw InsufficientStockException(
          'Not enough stock for ${product.name}. '
          'Available: ${product.stock}, requested: $quantity.',
        );
      }
    }

    // Create sale items
    List<SaleItem> items = [];

    for (var entry in cart.entries) {
      Product product = inventoryService.findById(entry.key);
      int quantity = entry.value;

      SaleItem item = SaleItem(
        product: product,
        quantity: quantity,
      );

      items.add(item);
    }

    // Reduce stock after all checks succeed
    for (var entry in cart.entries) {
      Product product = inventoryService.findById(entry.key);
      product.reduceStock(entry.value);
    }

    // Create sale
    Sale sale = Sale(
      id: 'S${_nextSaleId++}',
      dateTime: DateTime.now(),
      items: items,
      discountPercent: discountPercent,
    );

    // Save sale
    _sales.add(sale);

    return sale;
  }

  // Calculate daily report
  DailyReport calculateDailyReport(DateTime day) {
    List<Sale> dailySales = [];

    for (Sale sale in _sales) {
      if (sale.dateTime.year == day.year &&
          sale.dateTime.month == day.month &&
          sale.dateTime.day == day.day) {
        dailySales.add(sale);
      }
    }

    double totalSales = 0;

    for (Sale sale in dailySales) {
      totalSales += sale.total;
    }

    return DailyReport(
      date: day,
      transactionCount: dailySales.length,
      totalSales: totalSales,
    );
  }
}
