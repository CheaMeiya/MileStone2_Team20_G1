# ShopKeeper Lite — Milestone 2 (Model, Service, Test)

This covers the Model layer, Service layer, and Tests required for Milestone 2.

## How to run

1. Install the Dart SDK (comes bundled with Flutter, or standalone from dart.dev).
2. From this folder, run:
   ```
   dart pub get
   dart test
   ```
3. You should see 11 passing tests across two files.

## Structure

```
lib/
  model/
    product.dart     — Product entity (stock, price, low-stock check)
    sale_item.dart    — one line of a sale; AGGREGATES a Product
    sale.dart         — a completed transaction; COMPOSES a list of SaleItems
  service/
    inventory_service.dart  — add/search/restock products, low-stock list
    sales_service.dart      — processSale() and calculateDailyReport()
test/
  inventory_service_test.dart
  sales_service_test.dart
```

## Mapping to the assignment requirements

**Model layer**
- 3 classes: `Product`, `SaleItem`, `Sale`
- Composition: `Sale` owns its `List<SaleItem>` — a SaleItem has no life outside its Sale
- Aggregation: `SaleItem` references a `Product` — the Product exists independently in the catalog

**Service layer**
- `InventoryService`: `addProduct`, `restockProduct`, `getLowStockProducts`, `searchByName`
- `SalesService`: `processSale` (multi-entity: touches Product + Sale + SaleItem together), `calculateDailyReport`
- Business rule: `processSale` checks stock on every line **before** deducting anything, so a sale either fully succeeds or fully fails
- Business rule: quantities (restock, sale lines) must be positive

**Test layer** — 11 tests total, covering:
- Normal cases (successful restock, successful sale, discount math, daily report totals)
- Invalid cases (negative/zero quantity, unknown product id, insufficient stock, empty cart)
- Boundary cases (stock exactly at the low-stock threshold, selling exactly the last unit in stock)

## If you're using Flutter instead of plain Dart

Copy the `lib/model` and `lib/service` folders into your existing Flutter project's `lib/` folder,
and `test/` into your project's `test/` folder. Keep the package name in `pubspec.yaml` as
`shopkeeper_lite` (or update the `package:shopkeeper_lite/...` imports in the test files to match
your own project's name).
