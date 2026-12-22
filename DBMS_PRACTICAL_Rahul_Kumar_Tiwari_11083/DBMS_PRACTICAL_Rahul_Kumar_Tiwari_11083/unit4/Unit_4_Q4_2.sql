-- Name: Rahul_Kumar_Tiwari
-- Roll Number: RU-25-11083
-- Unit Number: 4
-- Question Number: 4.2
-- Practical Title: Normalization Case Study: 1NF to BCNF
-- PostgreSQL 15+

-- Original attributes:
-- Order_ID, Order_Date, Customer_ID, Customer_Name, Customer_City,
-- Product_ID, Product_Name, Unit_Price, Quantity.
-- FDs:
-- Order_ID -> Order_Date, Customer_ID
-- Customer_ID -> Customer_Name, Customer_City
-- Product_ID -> Product_Name, Unit_Price
-- (Order_ID, Product_ID) -> Quantity
-- Candidate key: (Order_ID, Product_ID).
--
-- 1NF: each field contains one atomic value.
-- 2NF: remove partial dependencies on Order_ID and Product_ID.
-- 3NF: remove transitive customer details from Orders.
-- BCNF: in each resulting relation, every determinant is a candidate key.

CREATE SCHEMA IF NOT EXISTS order_normalization;
SET search_path TO order_normalization;

-- 3NF/BCNF decomposition.
CREATE TABLE Customer (
    customer_id INTEGER PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    customer_city VARCHAR(60) NOT NULL
);
CREATE TABLE Product (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL CHECK(unit_price >= 0)
);
CREATE TABLE Orders (
    order_id INTEGER PRIMARY KEY,
    order_date DATE NOT NULL,
    customer_id INTEGER NOT NULL REFERENCES Customer(customer_id)
);
CREATE TABLE Order_Item (
    order_id INTEGER REFERENCES Orders(order_id) ON DELETE CASCADE,
    product_id INTEGER REFERENCES Product(product_id),
    quantity INTEGER NOT NULL CHECK(quantity > 0),
    PRIMARY KEY(order_id,product_id)
);

INSERT INTO Customer VALUES
(1,'Asha','Bhilai'),(2,'Rahul','Durg');
INSERT INTO Product VALUES
(10,'Keyboard',900),(20,'Mouse',500),(30,'Notebook',80);
INSERT INTO Orders VALUES
(100,'2026-12-01',1),(101,'2026-12-02',2);
INSERT INTO Order_Item VALUES
(100,10,1),(100,20,2),(101,30,5);

-- Reconstruct the original flattened view (lossless join demonstration).
CREATE OR REPLACE VIEW Original_Order_View AS
SELECT o.order_id,o.order_date,c.customer_id,c.customer_name,c.customer_city,
       p.product_id,p.product_name,p.unit_price,oi.quantity
FROM Orders o JOIN Customer c USING(customer_id)
JOIN Order_Item oi USING(order_id)
JOIN Product p USING(product_id);

SELECT * FROM Original_Order_View ORDER BY order_id,product_id;

-- Anomaly explanation:
-- Update anomaly: changing a customer city in every order row causes inconsistency.
-- Insertion anomaly: customer cannot be stored without an order in the flat table.
-- Deletion anomaly: deleting the only order could delete the only copy of customer data.
-- Lossless join: the decomposition joins on primary/foreign keys and reproduces rows.
-- Dependency preservation: each listed FD is enforceable within its corresponding table.
