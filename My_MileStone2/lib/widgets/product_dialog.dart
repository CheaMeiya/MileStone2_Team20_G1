
import 'package:flutter/material.dart';
import '../model/product.dart';

class ProductDialog extends StatefulWidget {
  final Product? product;

  const ProductDialog({super.key, this.product});

  @override
  State<ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<ProductDialog> {
  final idController = TextEditingController();
  final nameController = TextEditingController();
  final categoryController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController();

  String? error;

  @override
  void initState() {
    super.initState();

    // Fill the form when editing a product
    if (widget.product != null) {
      idController.text = widget.product!.id;
      nameController.text = widget.product!.name;
      categoryController.text = widget.product!.category;
      priceController.text = widget.product!.Price.toString();
      stockController.text = widget.product!.stock.toString();
    } else {
      idController.text =
          'P${DateTime.now().millisecondsSinceEpoch}';
      categoryController.text = 'General';
      stockController.text = '0';
    }
  }

  @override
  void dispose() {
    idController.dispose();
    nameController.dispose();
    categoryController.dispose();
    priceController.dispose();
    stockController.dispose();
    super.dispose();
  }

  void saveProduct() {
    double? price = double.tryParse(priceController.text);
    int? stock = int.tryParse(stockController.text);

    if (idController.text.isEmpty ||
        nameController.text.isEmpty ||
        price == null ||
        price < 0 ||
        stock == null ||
        stock < 0) {
      setState(() {
        error = 'Please enter valid product information';
      });
      return;
    }

    final product = Product(
      id: idController.text.trim(),
      name: nameController.text.trim(),
      category: categoryController.text.trim().isEmpty
          ? 'General'
          : categoryController.text.trim(),
      Price: price,
      stock: stock,
      minStock: widget.product?.minStock ?? 5,
    );

    Navigator.pop(context, product);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.product == null ? 'Add Product' : 'Edit Product',
      ),

      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: idController,
              enabled: widget.product == null,
              decoration: const InputDecoration(labelText: 'Product ID'),
            ),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Product Name'),
            ),
            TextField(
              controller: categoryController,
              decoration: const InputDecoration(labelText: 'Category'),
            ),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Selling Price'),
            ),
            TextField(
              controller: stockController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Stock'),
            ),

            if (error != null)
              Text(
                error!,
                style: const TextStyle(color: Colors.red),
              ),
          ],
        ),
      ),

      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: saveProduct,
          child: const Text('Save Product'),
        ),
      ],
    );
  }
}
