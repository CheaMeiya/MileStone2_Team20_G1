import '../model/product.dart';
import '../model/sale.dart';
import '../model/sale_item.dart';
import 'inventory_service.dart';

class InsufficientStockException implements Exception {
  final String message;

  InsufficientStockException(this.message);

  @override
  String toString() {
    return message;
  }
}

// Details used by the Stock Alert screen for one product.
class StockAlert {
  final Product product;
  final int unitsSoldLast7Days;
  final double averageDailySales;
  final double safetyStock;
  final int reorderPoint;
  final bool hasSalesHistory;

  StockAlert({
    required this.product,
    required this.unitsSoldLast7Days,
    required this.averageDailySales,
    required this.safetyStock,
    required this.reorderPoint,
    required this.hasSalesHistory,
  });

  bool get isLowStock => product.stock <= reorderPoint;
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
  static const int stockAnalysisDays = 7;
  static const double safetyStockRate = 0.10;
  static const int replenishmentDays = 1;

  final InventoryService inventoryService;
  final List<Sale> sales = [];

  int _nextSaleId = 1;

  SalesService(this.inventoryService);

  // Get all sales
  List<Sale> get allSales {
    return sales;
  }

  // Process a sale using product ID and quantity.
  // dateTime is optional and mainly useful for importing/testing dated sales.
  Sale processSale(
    Map<String, int> cart, {
    double discountPercent = 0,
    DateTime? dateTime,
  }) {
    if (cart.isEmpty) {
      throw ArgumentError('Cart is empty');
    }

    if (discountPercent < 0 || discountPercent > 100) {
      throw ArgumentError(
        'Discount must be between 0 and 100',
      );
    }

    // Validate every line before reducing any stock.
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

    List<SaleItem> items = [];
    for (var entry in cart.entries) {
      Product product = inventoryService.findById(entry.key);
      items.add(SaleItem(product: product, quantity: entry.value));
    }

    for (var entry in cart.entries) {
      inventoryService.findById(entry.key).reduceStock(entry.value);
    }

    final sale = Sale(
      id: 'S${_nextSaleId++}',
      dateTime: dateTime ?? DateTime.now(),
      items: items,
      discountPercent: discountPercent,
    );

    sales.add(sale);
    return sale;
  }

  /// Calculates a dynamic stock alert for every product.
  ///
  /// Reorder point = average daily sales * 1 replenishment day
  ///                 + 10% safety stock, rounded up.
  /// If there were no sales in the last 7 days, minStock is used only as a
  /// fallback for a new/inactive product.
  List<StockAlert> getStockAlerts({DateTime? asOf}) {
    final referenceDate = asOf ?? DateTime.now();
    final endExclusive = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    ).add(const Duration(days: 1));
    final startInclusive = endExclusive.subtract(
      const Duration(days: stockAnalysisDays),
    );

    final alerts = <StockAlert>[];

    for (final product in inventoryService.products) {
      int unitsSold = 0;

      for (final sale in sales) {
        final saleDate = sale.dateTime;
        final inWindow = !saleDate.isBefore(startInclusive) &&
            saleDate.isBefore(endExclusive);
        if (!inWindow) continue;

        for (final item in sale.items) {
          if (item.product.id == product.id) {
            unitsSold += item.quantity;
          }
        }
      }

      final hasSalesHistory = unitsSold > 0;
      final averageDailySales = unitsSold / stockAnalysisDays;
      final safetyStock = averageDailySales * safetyStockRate;

      final int reorderPoint;
      if (hasSalesHistory) {
        reorderPoint = (averageDailySales * replenishmentDays + safetyStock).ceil();
      } else {
        // Keep the existing minStock value only as a fallback when no recent
        // sales data exists for this product.
        reorderPoint = product.minStock;
      }

      alerts.add(
        StockAlert(
          product: product,
          unitsSoldLast7Days: unitsSold,
          averageDailySales: averageDailySales,
          safetyStock: safetyStock,
          reorderPoint: reorderPoint,
          hasSalesHistory: hasSalesHistory,
        ),
      );
    }

    return alerts;
  }

  // Products that need restocking, based on dynamic sales history.
  List<Product> getLowStockProducts({DateTime? asOf}) {
    return getStockAlerts(asOf: asOf)
        .where((alert) => alert.isLowStock)
        .map((alert) => alert.product)
        .toList();
  }

  // Calculate daily report
  DailyReport calculateDailyReport(DateTime day) {
    final dailySales = sales.where((sale) {
      return sale.dateTime.year == day.year &&
          sale.dateTime.month == day.month &&
          sale.dateTime.day == day.day;
    }).toList();

    double totalSales = 0;
    for (final sale in dailySales) {
      totalSales += sale.total;
    }

    return DailyReport(
      date: day,
      transactionCount: dailySales.length,
      totalSales: totalSales,
    );
  }
}
