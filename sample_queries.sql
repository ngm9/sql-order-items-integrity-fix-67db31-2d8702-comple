-- ============================================================
-- VERIFICATION: orphaned order_items (should return 0 rows)
-- ============================================================

-- order_items whose order_id has no matching orders row
SELECT oi.order_item_id, oi.order_id, oi.product_id, oi.quantity
FROM order_items oi
LEFT JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- order_items whose product_id has no matching products row
SELECT oi.order_item_id, oi.order_id, oi.product_id, oi.quantity
FROM order_items oi
LEFT JOIN products p ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

-- order_items with quantity <= 0 (should return 0 rows)
SELECT order_item_id, order_id, product_id, quantity
FROM order_items
WHERE quantity <= 0;

-- ============================================================
-- VERIFICATION: full JOIN across all four tables (all rows)
-- Confirms every order_item links to a valid order, customer,
-- and product with a strictly positive quantity.
-- ============================================================
SELECT oi.order_item_id,
       c.full_name        AS customer,
       o.order_id,
       o.order_date,
       p.product_name,
       oi.quantity,
       oi.unit_price,
       (oi.quantity * oi.unit_price) AS line_total
FROM order_items oi
JOIN orders   o ON oi.order_id   = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
JOIN products  p ON oi.product_id = p.product_id
ORDER BY oi.order_item_id;

-- ============================================================
-- BUSINESS QUERY: total spent per customer
-- ============================================================
SELECT c.customer_id,
       c.full_name,
       SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.full_name
ORDER BY total_spent DESC NULLS LAST;

-- ============================================================
-- CONSTRAINT TESTS: each statement below must FAIL
-- (uncomment individually to verify enforcement)
-- ============================================================

-- 1. FK violation: order_id=999 does not exist
-- INSERT INTO order_items (order_id, product_id, quantity, unit_price)
-- VALUES (999, 1, 1, 799.00);

-- 2. FK violation: product_id=999 does not exist
-- INSERT INTO order_items (order_id, product_id, quantity, unit_price)
-- VALUES (1, 999, 1, 799.00);

-- 3. CHECK violation: quantity = 0
-- INSERT INTO order_items (order_id, product_id, quantity, unit_price)
-- VALUES (1, 1, 0, 799.00);

-- 4. CHECK violation: quantity = -5
-- INSERT INTO order_items (order_id, product_id, quantity, unit_price)
-- VALUES (1, 1, -5, 799.00);
