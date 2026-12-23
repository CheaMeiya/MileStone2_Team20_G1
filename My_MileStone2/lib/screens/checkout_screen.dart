
import 'package:flutter/material.dart';
import '../model/product.dart';

class CheckoutScreen extends StatefulWidget {
  final List<Product> products;
  final Map<String, int> cart;

  final double discount;
  final double subtotal;
  final double total;

  final void Function(Product, int) onChangeQuantity;
  final ValueChanged<double> onDiscount;
  final VoidCallback onComplete;

  const CheckoutScreen({
    super.key,
    required this.products,
    required this.cart,
    required this.discount,
    required this.subtotal,
    required this.total,
    required this.onChangeQuantity,
    required this.onDiscount,
    required this.onComplete,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late final TextEditingController discountController;

  @override
  void initState() {
    super.initState();

    discountController = TextEditingController(
      text: widget.discount == 0 ? '' : widget.discount.toString(),
    );
  }

  @override
  void dispose() {
    discountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Page title
        const Padding(
          padding: EdgeInsets.all(16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Checkout',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),

        // Cart products
        Expanded(
          child: widget.cart.isEmpty
              ? const Center(
                  child: Text('Your cart is empty'),
                )
              : ListView(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Your Cart',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    ...widget.cart.entries.map((entry) {
                      final product = widget.products.firstWhere(
                        (p) => p.id == entry.key,
                      );

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 5,
                        ),
                        child: ListTile(
                          title: Text(product.name),
                          subtitle: Text(
                            '\$${product.Price.toStringAsFixed(2)} each',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () {
                                  widget.onChangeQuantity(product, -1);
                                },
                                icon: const Icon(Icons.remove_circle_outline),
                              ),

                              Text(
                                '${entry.value}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              IconButton(
                                onPressed: () {
                                  widget.onChangeQuantity(product, 1);
                                },
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    // Discount input
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: formKey,
                        child: TextFormField(
                          controller: discountController,
                          keyboardType:
                              const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Discount (%)',
                            hintText: 'Enter discount from 0 to 100',
                            prefixIcon: Icon(Icons.percent),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return null;
                            }

                            final number = double.tryParse(value);

                            if (number == null) {
                              return 'Please enter a valid number';
                            }

                            if (number < 0 || number > 100) {
                              return 'Discount must be between 0 and 100';
                            }

                            return null;
                          },
                          onChanged: (value) {
                            if (value.trim().isEmpty) {
                              widget.onDiscount(0);
                              return;
                            }

                            final number = double.tryParse(value);

                            if (number != null &&
                                number >= 0 &&
                                number <= 100) {
                              widget.onDiscount(number);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
        ),

        // Price summary
        if (widget.cart.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(
                  color: Color(0xFFE7EBE8),
                ),
              ),
            ),
            child: Column(
              children: [
                _priceRow('Subtotal', widget.subtotal),

                _priceRow(
                  'Discount (${widget.discount.toStringAsFixed(1)}%)',
                  widget.subtotal - widget.total,
                ),

                const Divider(),

                _priceRow(
                  'Total',
                  widget.total,
                  bold: true,
                ),

                const SizedBox(height: 15),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                        widget.onComplete();
                      }
                    },
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Complete Sale'),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // Display price information
  Widget _priceRow(
    String label,
    double amount, {
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            '\$${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: bold ? 20 : 14,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}