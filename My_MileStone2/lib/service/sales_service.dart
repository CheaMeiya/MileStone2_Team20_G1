import '../model/sale.dart';
import '../model/sale_item.dart';
import 'inventory_service.dart';

class InsufficientStockException implements Exception {
  final String message;
  InsufficientStockException(this.message);
  @override
  String toString() => 'InsufficientStockException: $message';
}

/// Summary of everything sold on one calendar day.
class DailyReport {
  final DateTime date;
  final int transactionCount;
  final double totalSales;
  final double totalProfit;
  final String? bestSellerProductId;

  DailyReport({
    required this.date,
    required this.transactionCount,
    required this.totalSales,
    required this.totalProfit,
    required this.bestSellerProductId,
  });
}

/// Business operations for turning a cart into a completed Sale.
///
/// Depends on [InventoryService] because processing a sale always
/// involves both Products and Sales together.
class SalesService {
  final InventoryService inventoryService;
  final List<Sale> _sales = [];
  int _nextSaleId = 1;

  SalesService(this.inventoryService);

  List<Sale> get allSales => List.unmodifiable(_sales);

  /// Processes a sale for [cart], a map of productId -> quantity requested.
  ///
  /// Business rule: every line is checked against available stock BEFORE
  /// any stock is deducted, so a sale either fully succeeds or fully fails
  /// -- it never leaves stock partially updated.
  Sale processSale(Map<String, int> cart, {double discountPercent = 0}) {
    if (cart.isEmpty) {
      throw StateError('Cannot process a sale with an empty cart.');
    }

    // Validate every line first.
    for (final entry in cart.entries) {
      final product = inventoryService.findById(entry.key);
      final requestedQty = entry.value;
      if (requestedQty <= 0) {
        throw ArgumentError(
          'Requested quantity for "${product.name}" must be greater than zero.',
        );
      }
      if (requestedQty > product.stock) {
        throw InsufficientStockException(
          'Not enough stock for "${product.name}". '
          'Available: ${product.stock}, requested: $requestedQty.',
        );
      }
    }

    // All lines are valid: now build the sale and deduct stock.
    final items = <SaleItem>[];
    for (final entry in cart.entries) {
      final product = inventoryService.findById(entry.key);
      final quantity = entry.value;
      items.add(
        SaleItem(product: product, quantity: quantity, unitPrice: product.sellPrice),
      );
      product.reduceStock(quantity);
    }

    final sale = Sale(
      id: 'S${_nextSaleId++}',
      dateTime: DateTime.now(),
      items: items,
      discountPercent: discountPercent,
    );
    _sales.add(sale);
    return sale;
  }

  /// Builds a summary of all sales made on the same calendar date as [day].
  DailyReport calculateDailyReport(DateTime day) {
    final salesOnDay = _sales
        .where((s) =>
            s.dateTime.year == day.year &&
            s.dateTime.month == day.month &&
            s.dateTime.day == day.day)
        .toList();

    final totalSales = salesOnDay.fold(0.0, (sum, s) => sum + s.total);
    final totalProfit = salesOnDay.fold(0.0, (sum, s) => sum + s.profit);

    final soldQuantities = <String, int>{};
    for (final sale in salesOnDay) {
      for (final item in sale.items) {
        soldQuantities[item.product.id] =
            (soldQuantities[item.product.id] ?? 0) + item.quantity;
      }
    }

    String? bestSellerId;
    int bestSellerQty = 0;
    soldQuantities.forEach((productId, qty) {
      if (qty > bestSellerQty) {
        bestSellerQty = qty;
        bestSellerId = productId;
      }
    });

    return DailyReport(
      date: day,
      transactionCount: salesOnDay.length,
      totalSales: totalSales,
      totalProfit: totalProfit,
      bestSellerProductId: bestSellerId,
    );
  }
}
