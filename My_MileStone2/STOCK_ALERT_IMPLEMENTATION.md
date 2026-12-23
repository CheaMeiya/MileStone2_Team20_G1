# Dynamic Stock Alert

The stock alert uses the number of units sold in the last seven calendar days. Replenishment time is fixed at one day.

- Average daily sales = units sold in 7 days / 7.
- Safety stock = 10% of average daily sales.
- Reorder point = ceiling(average daily sales × 1 day + safety stock).
- A product is low stock when current stock is less than or equal to its reorder point.

If there were no sales in the last seven days, the model's existing `minStock` value is used only as a fallback for a new or inactive product. The product form does not ask the shopkeeper to configure a minimum stock level.

`SalesService.getStockAlerts()` returns the calculation details for each product. `SalesService.getLowStockProducts()` returns products that need restocking. Checkout validates all cart lines before reducing any stock, then records the sale; those sale records feed the next stock calculation.
