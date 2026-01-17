-- 2.1
SELECT
    c.name AS client_name,
    SUM(oi.quantity * oi.price_at_order) AS total_amount
FROM clients c
JOIN orders o ON o.client_id = c.id
JOIN order_items oi ON oi.order_id = o.id
GROUP BY c.name;


-- 2.2
SELECT
    p.id AS category_id,
    p.name AS category_name,
    COUNT(c.id) AS children_count
FROM categories p
LEFT JOIN categories c ON c.parent_id = p.id
GROUP BY p.id, p.name
ORDER BY p.name;


-- 2.3.1
CREATE OR REPLACE VIEW top_5_products_last_month AS
WITH RECURSIVE cat_root AS (
    SELECT
        id,
        name,
        parent_id,
        id AS root_id,
        name AS root_name
    FROM categories
    WHERE parent_id IS NULL

    UNION ALL

    SELECT
        c.id,
        c.name,
        c.parent_id,
        r.root_id,
        r.root_name
    FROM categories c
    JOIN cat_root r ON c.parent_id = r.id
),
product_root_category AS (
    SELECT
        p.id AS product_id,
        r.root_name AS root_category_name
    FROM products p
    JOIN cat_root r ON r.id = p.category_id
)
SELECT
    p.name AS product_name,
    prc.root_category_name AS category_level_1,
    SUM(oi.quantity) AS total_quantity
FROM order_items oi
JOIN orders o ON o.id = oi.order_id
JOIN products p ON p.id = oi.product_id
JOIN product_root_category prc ON prc.product_id = p.id
WHERE o.created_at >= date_trunc('month', now() - interval '1 month')
  AND o.created_at < date_trunc('month', now())
GROUP BY p.name, prc.root_category_name
ORDER BY total_quantity DESC
LIMIT 5;

