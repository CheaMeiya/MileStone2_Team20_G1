# Sobay Mart — Flutter Shop Management App

A Flutter app for a small shop, based on the models and services from your Milestone 2 project.

## Main navigation
- **Products** — search products by name, add products, edit details, delete products, and add items to the cart.
- **Stock** — open from the bottom tab or the notification icon. See low-stock products, their sales rate, reorder point, and restock quantity.
- **Reports** — today's sales summary, recent transactions, and product sales from the last 7 days.
- **Checkout** — open from the cart icon at the top. Adjust quantities, apply a discount, and complete a sale. Checkout is not a bottom navigation tab.

## Dynamic stock alert rule
The app uses sales from the last 7 days:

```text
averageDailySales = unitsSoldLast7Days / 7
safetyStock = averageDailySales * 10%
reorderPoint = ceil(averageDailySales * 1 day + safetyStock)
lowStock = currentStock <= reorderPoint
```

Delivery is assumed to take **1 day**. There is no delivery-time setting and no manual minimum-stock field in the product form.

For a product with no sales in the last 7 days, the existing `minStock` value is used internally as a fallback so a new product can still receive an alert before it has sales history. Once it has recent sales, the dynamic calculation is used.

Example: 700 units sold in 7 days means 100 units/day. Safety stock is 10, so the reorder point is 110. If only 20 remain, the app marks it as Low Stock.

## Run on Windows
1. Extract this ZIP.
2. Open the extracted `ShopKeeper_Lite_Flutter` folder in VS Code.
3. Open the VS Code terminal (PowerShell) in that folder.
4. Generate Flutter platform folders:

   ```powershell
   flutter create .
   ```

5. Install packages:

   ```powershell
   flutter pub get
   ```

6. Start an Android emulator or connect an Android phone with USB debugging enabled.
7. Run:

   ```powershell
   flutter run
   ```

## Data note
This version keeps products and sales in memory while the app is running. The sample products and any changes reset when the app restarts. It does not connect to a server or Firebase. SQLite/local persistence is not included in this build yet.

## Project structure
```text
lib/
  main.dart
  model/
    product.dart
    sale.dart
    sale_item.dart
  service/
    inventory_service.dart
    sales_service.dart
test/
  inventory_service_test.dart
  sales_service_test.dart
STOCK_ALERT_IMPLEMENTATION.md
```


## Flutter folder structure

```text
lib/
├── main.dart                 # App entry point
├── app.dart                  # MaterialApp setup
├── model/                    # Product and sale data classes
├── services/                 # Inventory and sales logic
├── screens/
│   └── home_screen.dart      # Main navigation and app screens
├── widgets/
│   └── product_dialog.dart   # Add/edit product dialog
└── theme/
    └── app_theme.dart        # Shared colors and theme
```

The UI is separated from the models and services. The main screen calls the
services to update inventory and process sales; widgets are kept in their own
files so they can be reused.

## Screen file structure

Each app screen is separated into its own Dart file:

- `lib/screens/home_screen.dart` — app navigation and shared state
- `lib/screens/products_screen.dart` — product list and search
- `lib/screens/stock_screen.dart` — inventory overview
- `lib/screens/stock_alert_screen.dart` — dynamic low-stock alerts
- `lib/screens/checkout_screen.dart` — shopping cart and checkout
- `lib/screens/reports_screen.dart` — daily sales and transaction reports
- `lib/widgets/product_tile.dart` — reusable product row used by multiple screens

All screens remain part of one Flutter application and share the same inventory and sales services through `ShopHome`.
