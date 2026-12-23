
import 'package:flutter/material.dart';
import '../model/product.dart';
import '../services/sales_service.dart';

class ProductTile extends StatelessWidget {
  final Product product;
  final StockAlert alert;

  final VoidCallback? onAddToCart;
  final VoidCallback? onRestock;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ProductTile({
    super.key,
    required this.product,
    required this.alert,
    this.onAddToCart,
    this.onRestock,
    this.onEdit,
    this.onDelete,
  });

  IconData get categoryIcon {
    final category = product.category.toLowerCase();

    if (category.contains('drink')) {
      return Icons.local_drink_outlined;
    }

    if (category.contains('food')) {
      return Icons.ramen_dining_outlined;
    }

    if (category.contains('care')) {
      return Icons.spa_outlined;
    }

    return Icons.shopping_bag_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final low = alert.isLowStock;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 5,
      ),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              // Product icon
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF3EF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  categoryIcon,
                  color: const Color(0xFF176B5B),
                ),
              ),

              const SizedBox(width: 12),

              // Product information
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    Text(
                      '${product.category} • \$${product.Price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      '${product.stock} in stock',
                      style: TextStyle(
                        fontSize: 11,
                        color: low ? Colors.red : Colors.grey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // Restock button
              if (onRestock != null)
                TextButton(
                  onPressed: onRestock,
                  child: const Text('+ Add stock'),
                ),

              // Edit and delete menu
              if (onEdit != null || onDelete != null)
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      onEdit?.call();
                    }

                    if (value == 'delete') {
                      onDelete?.call();
                    }
                  },
                  itemBuilder: (context) => [
                    if (onEdit != null)
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit'),
                      ),
                    if (onDelete != null)
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete'),
                      ),
                  ],
                ),

              // Add to cart button
              if (onAddToCart != null)
                IconButton(
                  onPressed: onAddToCart,
                  icon: const Icon(
                    Icons.add_circle_outline,
                    color: Color(0xFF176B5B),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
