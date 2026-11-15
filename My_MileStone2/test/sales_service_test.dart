import 'package:test/test.dart';
import 'package:shopkeeper_lite/model/product.dart';
import 'package:shopkeeper_lite/service/inventory_service.dart';
import 'package:shopkeeper_lite/service/sales_service.dart';

Product cocaCola({int stock = 10}) => Product(
      id: 'P1',
      name: 'Coca-Cola 330ml',
      barcode: '8850999',
      category: 'Drinks',
      costPrice: 0.35,
      sellPrice: 0.60,
      stock: stock,
      minStock: 5,
    );

void main() {
  late InventoryService inventory;
  late SalesService sales;

  setUp(() {
    inventory = InventoryService();
    sales = SalesService(inventory);
    inventory.addProduct(cocaCola(stock: 10));
  });

  group('SalesService.processSale', () {
    test(
        'Normal: selling within available stock reduces stock and returns '
        'the correct total', () {
      final sale = sales.processSale({'P1': 3});

      expect(inventory.findById('P1').stock, 7);
      expect(sale.total, closeTo(1.80, 0.001));
      expect(sale.itemCount, 3);
    });

    test(
        'Invalid: selling more than available stock throws and leaves '
        'stock unchanged', () {
      expect(
        () => sales.processSale({'P1': 100}),
        throwsA(isA<InsufficientStockException>()),
      );
      expect(inventory.findById('P1').stock, 10);
    });

    test(
        'Boundary: selling exactly the remaining stock succeeds and '
        'leaves zero stock', () {
      final sale = sales.processSale({'P1': 10});

      expect(inventory.findById('P1').stock, 0);
      expect(sale.total, closeTo(6.00, 0.001));
    });

    test('Invalid: processing a sale with an empty cart throws', () {
      expect(() => sales.processSale({}), throwsStateError);
    });

    test('Normal: a discount lowers the total but not the subtotal', () {
      final sale = sales.processSale({'P1': 5}, discountPercent: 10);

      expect(sale.subtotal, closeTo(3.00, 0.001));
      expect(sale.total, closeTo(2.70, 0.001));
    });
  });

  group('SalesService.calculateDailyReport', () {
    test('Normal: report totals match the sales made on that day', () {
      sales.processSale({'P1': 2});
      sales.processSale({'P1': 1});

      final report = sales.calculateDailyReport(DateTime.now());

      expect(report.transactionCount, 2);
      expect(report.totalSales, closeTo(1.80, 0.001));
      expect(report.bestSellerProductId, 'P1');
    });
  });
}
