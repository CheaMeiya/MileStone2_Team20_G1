import 'package:test/test.dart';
import 'package:shopkeeper_lite/model/product.dart';
import 'package:shopkeeper_lite/service/inventory_service.dart';

Product sampleProduct({String id = 'P1', int stock = 10, int minStock = 5}) {
  return Product(
    id: id,
    name: 'Coca-Cola 330ml',
    barcode: '8850999',
    category: 'Drinks',
    costPrice: 0.35,
    sellPrice: 0.60,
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

  group('InventoryService.getLowStockProducts', () {
    test('Boundary: a product exactly at its minimum stock is not yet low', () {
      final service = InventoryService();
      service.addProduct(sampleProduct(id: 'P2', stock: 5, minStock: 5));

      // stock == minStock, not below it, so our rule (stock < minStock)
      // does not flag it yet -- this is the edge of the rule.
      expect(service.getLowStockProducts(), isEmpty);
    });

    test('Normal: a product below its minimum stock is returned as low stock', () {
      final service = InventoryService();
      service.addProduct(sampleProduct(id: 'P3', stock: 2, minStock: 5));

      final lowStock = service.getLowStockProducts();

      expect(lowStock.length, 1);
      expect(lowStock.first.id, 'P3');
    });
  });
}
