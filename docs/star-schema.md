# Star Schema — Day 21

```mermaid
erDiagram
    dim_product ||--o{ fact_order_items : "product_id"
    dim_seller ||--o{ fact_order_items : "seller_id"
    dim_customer ||--o{ fact_order_items : "customer_unique_id"
    dim_customer_history ||--o{ fact_order_items : "customer_id"
    dim_date ||--o{ fact_order_items : "purchase_date"

    dim_customer ||--o{ fact_orders : "customer_unique_id"
    dim_customer_history ||--o{ fact_orders : "customer_id"
    dim_date ||--o{ fact_orders : "purchase_date"
```

## Table Grains

- `fact_order_items`: One row is one item of one order.
- `fact_orders`: One row is one order.
- `dim_product`: One row is one product.
- `dim_seller`: One row is one seller.
- `dim_customer`: One row is one customer (person).
- `dim_date`: One row is one calendar date.
- `dim_customer_history`: One row is one customer address version (`customer_id`).
