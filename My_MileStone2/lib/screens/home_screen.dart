
import 'package:flutter/material.dart';

import '../model/product.dart';
import '../model/sale.dart';
import '../services/inventory_service.dart';
import '../services/sales_service.dart';
import '../widgets/product_dialog.dart';

import 'checkout_screen.dart';
import 'products_screen.dart';
import 'reports_screen.dart';
import 'stock_alert_screen.dart';
import 'stock_screen.dart';

class ShopHome extends StatefulWidget {
  const ShopHome({super.key});

  @override
  State<ShopHome> createState() => _ShopHomeState();
}

class _ShopHomeState extends State<ShopHome> {
  final InventoryService inventory = InventoryService();
  late final SalesService sales;

  int selectedTab = 0;

  bool showCheckout = false;
  bool showStockAlerts = false;

  final Map<String, int> cart = {};

  String search = '';
  double discount = 0;

  @override
  void initState() {
    super.initState();

    sales = SalesService(inventory);

    // Sample products
    inventory.addProduct(
      Product(
        id: 'P001',
        name: 'Coca-Cola 330ml',
        category: 'Drinks',
        Price: 0.60,
        stock: 20,
        minStock: 5,
      ),
    );

    inventory.addProduct(
      Product(
        id: 'P002',
        name: 'Soap Bar',
        category: 'Personal Care',
        Price: 1.25,
        stock: 3,
        minStock: 5,
      ),
    );

    inventory.addProduct(
      Product(
        id: 'P003',
        name: 'Instant Noodles',
        category: 'Food',
        Price: 0.50,
        stock: 9,
        minStock: 5,
      ),
    );

    inventory.addProduct(
      Product(
        id: 'P004',
        name: 'Mineral Water 500ml',
        category: 'Drinks',
        Price: 0.40,
        stock: 24,
        minStock: 6,
      ),
    );

    inventory.addProduct(
      Product(
        id: 'P005',
        name: 'Potato Chips',
        category: 'Snacks',
        Price: 1.00,
        stock: 15,
        minStock: 5,
      ),
    );
  }

  // Calculate cart subtotal
  double get cartSubtotal {
    double result = 0;

    for (final entry in cart.entries) {
      final product = inventory.findById(entry.key);
      result += product.Price * entry.value;
    }

    return result;
  }

  // Calculate total after discount
  double get cartTotal {
    return cartSubtotal * (1 - discount / 100);
  }

  // Calculate total cart quantity
  int get cartQuantity {
    return cart.values.fold(
      0,
      (sum, quantity) => sum + quantity,
    );
  }

  // Get stock alerts
  List<StockAlert> get alerts {
    return sales.getStockAlerts();
  }

  // Show message
  void notify(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Add or edit product
  Future<void> openProductForm({Product? product}) async {
    final result = await showDialog<Product>(
      context: context,
      builder: (_) => ProductDialog(product: product),
    );

    if (result == null || !mounted) return;

    try {
      setState(() {
        if (product == null) {
          inventory.addProduct(result);
        } else {
          inventory.updateProduct(
            productId: product.id,
            updatedProduct: result,
          );
        }
      });
    } catch (error) {
      notify(error.toString());
    }
  }

  // Restock product
  Future<void> restock(Product product) async {
    final controller = TextEditingController(text: '10');

    final amount = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Restock ${product.name}'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Quantity',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final value = int.tryParse(controller.text);

                if (value != null && value > 0) {
                  Navigator.pop(dialogContext, value);
                }
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (amount == null || !mounted) return;

    setState(() {
      inventory.restockProduct(product.id, amount);
    });

    notify('${product.name} restocked');
  }

  // Add product to cart
  void addToCart(Product product) {
    final quantity = cart[product.id] ?? 0;

    if (quantity >= product.stock) {
      notify('Not enough stock');
      return;
    }

    setState(() {
      cart[product.id] = quantity + 1;
    });
  }

  // Change cart quantity
  void changeCart(Product product, int change) {
    setState(() {
      final quantity = (cart[product.id] ?? 0) + change;

      if (quantity <= 0) {
        cart.remove(product.id);
      } else if (quantity <= product.stock) {
        cart[product.id] = quantity;
      } else {
        notify('Not enough stock');
      }
    });
  }

  // Complete sale
  void completeSale() {
    try {
      final Sale sale = sales.processSale(
        cart,
        discountPercent: discount,
      );

      setState(() {
        cart.clear();
        discount = 0;
        showCheckout = false;
        showStockAlerts = false;
        selectedTab = 0;
      });

      notify('Sale ${sale.id} completed');
    } catch (error) {
      notify(error.toString());
    }
  }

  // Delete product
  void deleteProduct(Product product) {
    setState(() {
      inventory.removeProduct(product.id);
      cart.remove(product.id);
    });

    notify('${product.name} deleted');
  }

  @override
  Widget build(BuildContext context) {
    final lowCount = alerts.where(
      (alert) => alert.isLowStock,
    ).length;

    Widget page;

    // Checkout screen
    if (showCheckout) {
      page = CheckoutScreen(
        products: inventory.products,
        cart: cart,
        discount: discount,
        subtotal: cartSubtotal,
        total: cartTotal,
        onChangeQuantity: changeCart,
        onDiscount: (value) {
          setState(() {
            discount = value;
          });
        },
        onComplete: completeSale,
      );
    }

    // Stock alert screen
    else if (showStockAlerts) {
      page = StockAlertScreen(
        alerts: alerts,
        onRestock: restock,
      );
    }

    // Main screens
    else {
      page = IndexedStack(
        index: selectedTab,
        children: [
          ProductsScreen(
            products: inventory.products,
            alerts: alerts,
            search: search,
            onSearch: (value) {
              setState(() {
                search = value;
              });
            },
            onAdd: () => openProductForm(),
            onAddToCart: addToCart,
            onEdit: (product) {
              openProductForm(product: product);
            },
            onDelete: deleteProduct,
          ),

          StockScreen(
            alerts: alerts,
            onRestock: restock,
          ),

          ReportsScreen(
            sales: sales,
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: (showCheckout || showStockAlerts)
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  setState(() {
                    showCheckout = false;
                    showStockAlerts = false;
                  });
                },
              )
            : null,

        title: const Text(
          'Sobay Mart',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          // Stock alerts button
          IconButton(
            tooltip: 'Stock alerts',
            onPressed: () {
              setState(() {
                showCheckout = false;
                showStockAlerts = true;
              });
            },
            icon: Badge(
              isLabelVisible: lowCount > 0,
              label: Text('$lowCount'),
              child: const Icon(
                Icons.notifications_outlined,
              ),
            ),
          ),

          // Checkout button
          IconButton(
            tooltip: 'Checkout',
            onPressed: () {
              setState(() {
                showStockAlerts = false;
                showCheckout = !showCheckout;
              });
            },
            icon: Badge(
              isLabelVisible: cartQuantity > 0,
              label: Text('$cartQuantity'),
              child: const Icon(
                Icons.shopping_cart_outlined,
              ),
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: page,
      ),

      // Bottom navigation
      bottomNavigationBar: (showCheckout || showStockAlerts)
          ? null
          : NavigationBar(
              selectedIndex: selectedTab,
              onDestinationSelected: (index) {
                setState(() {
                  selectedTab = index;
                });
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  label: 'Products',
                ),
                NavigationDestination(
                  icon: Icon(Icons.warehouse_outlined),
                  label: 'Stock',
                ),
                NavigationDestination(
                  icon: Icon(Icons.bar_chart),
                  label: 'Reports',
                ),
              ],
            ),
    );
  }
}
