# Data Notes

This project uses the Brazilian E-Commerce Public Dataset by Olist.

The original CSV files are not included in this repository. They were loaded into PostgreSQL locally and used to create the analysis outputs stored in this folder.

## Source Tables Used

- `olist_customers_dataset.csv`
- `olist_orders_dataset.csv`
- `olist_order_items_dataset.csv`
- `olist_products_dataset.csv`

## Customer Identifier

`customer_unique_id` was used for retention analysis because it identifies the same customer across multiple orders.

`customer_id` was used only to join the customers and orders tables.

## Filters Applied

The main retention analysis includes only orders where:

```sql
order_status = 'delivered'