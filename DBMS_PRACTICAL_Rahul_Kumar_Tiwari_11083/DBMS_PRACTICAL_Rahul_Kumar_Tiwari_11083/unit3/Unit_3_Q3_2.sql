-- Name: Rahul_Kumar_Tiwari
-- Roll Number: RU-25-11083
-- Unit Number: 3
-- Question Number: 3.2
-- Practical Title: Retail Analytics Using Joins, Subqueries & Aggregates
-- PostgreSQL 15+

DROP SCHEMA IF EXISTS retail CASCADE;
CREATE SCHEMA retail;
SET search_path TO retail;

CREATE TABLE Customer (
    customer_id INTEGER PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(60)
);
CREATE TABLE Product (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(60) NOT NULL,
    price NUMERIC(10,2) NOT NULL CHECK(price >= 0)
);
CREATE TABLE Orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES Customer(customer_id),
    order_date DATE NOT NULL
);
CREATE TABLE Order_Item (
    order_id INTEGER REFERENCES Orders(order_id) ON DELETE CASCADE,
    product_id INTEGER REFERENCES Product(product_id),
    quantity INTEGER NOT NULL CHECK(quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL CHECK(unit_price >= 0),
    PRIMARY KEY(order_id,product_id)
);

INSERT INTO Customer VALUES
(1,'Asha','Bhilai'),(2,'Rahul','Durg'),(3,'Neha','Raipur'),(4,'Vikram','Bhilai');
INSERT INTO Product VALUES
(101,'Keyboard','Electronics',900),(102,'Mouse','Electronics',500),
(103,'Notebook','Stationery',80),(104,'Pen Set','Stationery',120),
(105,'Monitor','Electronics',8500);
INSERT INTO Orders VALUES
(1001,1,'2026-11-05'),(1002,2,'2026-11-18'),
(1003,1,'2026-12-02'),(1004,3,'2026-12-10');
INSERT INTO Order_Item VALUES
(1001,101,1,900),(1001,102,2,500),(1002,103,5,80),
(1003,105,1,8500),(1003,102,1,500),(1004,104,3,120);

-- 1. Customer-wise order totals (INNER JOIN + aggregate).
SELECT c.customer_name, COALESCE(SUM(oi.quantity*oi.unit_price),0) AS total_spent
FROM Customer c LEFT JOIN Orders o USING(customer_id)
LEFT JOIN Order_Item oi USING(order_id)
GROUP BY c.customer_id,c.customer_name ORDER BY total_spent DESC;

-- 2. Products never ordered (LEFT JOIN).
SELECT p.product_id,p.product_name FROM Product p
LEFT JOIN Order_Item oi USING(product_id) WHERE oi.product_id IS NULL;

-- 3. Highest-value order.
SELECT order_id, SUM(quantity*unit_price) AS order_total
FROM Order_Item GROUP BY order_id
ORDER BY order_total DESC LIMIT 1;

-- 4. Monthly revenue.
SELECT date_trunc('month',o.order_date)::date AS month,
       SUM(oi.quantity*oi.unit_price) AS revenue
FROM Orders o JOIN Order_Item oi USING(order_id)
GROUP BY 1 ORDER BY 1;

-- 5. Category-wise sales (GROUP BY and HAVING).
SELECT p.category,SUM(oi.quantity*oi.unit_price) AS sales
FROM Product p JOIN Order_Item oi USING(product_id)
GROUP BY p.category HAVING SUM(oi.quantity*oi.unit_price) > 500;

-- 6. Customers spending above average customer spend (subquery).
WITH spend AS (
 SELECT c.customer_id,c.customer_name,COALESCE(SUM(oi.quantity*oi.unit_price),0) total
 FROM Customer c LEFT JOIN Orders o USING(customer_id)
 LEFT JOIN Order_Item oi USING(order_id)
 GROUP BY c.customer_id,c.customer_name
)
SELECT * FROM spend WHERE total > (SELECT AVG(total) FROM spend);

-- 7. Correlated subquery: products priced above their category average.
SELECT p.product_name,p.category,p.price FROM Product p
WHERE p.price > (SELECT AVG(p2.price) FROM Product p2
                 WHERE p2.category=p.category);

-- 8. Non-correlated subquery: orders whose total exceeds 1000.
SELECT order_id FROM Order_Item GROUP BY order_id
HAVING SUM(quantity*unit_price) > (SELECT 1000::numeric);
