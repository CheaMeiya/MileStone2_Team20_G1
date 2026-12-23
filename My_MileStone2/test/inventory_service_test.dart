import 'package:test/test.dart';
import 'package:shopkeeper_lite/model/product.dart';
import 'package:shopkeeper_lite/services/inventory_service.dart';
import 'package:shopkeeper_lite/services/sales_service.dart';

Product sampleProduct({String id = 'P1', int stock = 10, int minStock = 5}) {
  return Product(
    id: id,
    name: 'Coca-Cola 330ml',
    category: 'Drinks',
    Price: 0.60,
    stock: stock,
    minStock: minStock,
  );
}

void main() {
  group('InventoryService.restockProduct', () {
    test('Normal: restocking increases stock by the given quantity', () {
      final service = InventoryService();
      final product = sampleProduct(stock: 4);
      service.addProduct(product);

      service.restockProduct('P1', 10);

      expect(product.stock, 14);
    });

    test('Invalid: restocking with a zero or negative quantity throws', () {
      final service = InventoryService();
      service.addProduct(sampleProduct(stock: 4));

      expect(() => service.restockProduct('P1', 0), throwsArgumentError);
      expect(() => service.restockProduct('P1', -5), throwsArgumentError);
    });

    test('Invalid: restocking a product id that does not exist throws', () {
      final service = InventoryService();
      service.addProduct(sampleProduct());

      expect(
        () => service.restockProduct('UNKNOWN', 5),
        throwsA(isA<ProductNotFoundException>()),
      );
    });
  });

  group('SalesService dynamic stock alerts', () {
    test('Uses 7-day average sales plus 10 percent safety stock', () {
      final inventory = InventoryService();
      final product = sampleProduct(stock: 720, minStock: 5);
      inventory.addProduct(product);
      final sales = SalesService(inventory);

      // 700 units sold in 7 days = 100 units/day.
      // Reorder point = 100 + 10 safety stock = 110.
      // 20 units remaining is therefore low stock.
      for (int day = 15; day <= 21; day++) {
        sales.processSale(
          {'P1': 100},
          dateTime: DateTime(2026, 12, day),
        );
      }

      // Selling 700 units from 720 leaves 20 in stock.

      final alert = sales.getStockAlerts(
        asOf: DateTime(2026, 12, 21),
      ).single;

      expect(alert.unitsSoldLast7Days, 700);
      expect(alert.averageDailySales, 100);
      expect(alert.safetyStock, 10);
      expect(alert.reorderPoint, 110);
      expect(alert.isLowStock, isTrue);
      expect(sales.getLowStockProducts(asOf: DateTime(2026, 12, 21)),
          contains(product));
    });

    test('Uses minStock only when there is no recent sales history', () {
      final inventory = InventoryService();
      final lowProduct = sampleProduct(stock: 4, minStock: 5);
      inventory.addProduct(lowProduct);
      final sales = SalesService(inventory);

      final alert = sales.getStockAlerts(
        asOf: DateTime(2026, 12, 21),
      ).single;

      expect(alert.hasSalesHistory, isFalse);
      expect(alert.reorderPoint, 5);
      expect(alert.isLowStock, isTrue);
    });

    test('Does not flag stock above the dynamic reorder point', () {
      final inventory = InventoryService();
      final product = sampleProduct(stock: 820, minStock: 5);
      inventory.addProduct(product);
      final sales = SalesService(inventory);

      for (int day = 15; day <= 21; day++) {
        sales.processSale(
          {'P1': 100},
          dateTime: DateTime(2026, 12, day),
        );
      }
      // Selling 700 units from 820 leaves 120 in stock.

      final alert = sales.getStockAlerts(
        asOf: DateTime(2026, 12, 21),
      ).single;

      expect(alert.reorderPoint, 110);
      expect(alert.isLowStock, isFalse);
    });
  });
}
