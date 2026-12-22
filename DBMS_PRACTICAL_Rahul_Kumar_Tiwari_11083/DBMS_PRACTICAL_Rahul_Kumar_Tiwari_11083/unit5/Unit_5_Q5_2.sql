-- Name: Rahul_Kumar_Tiwari
-- Roll Number: RU-25-11083
-- Unit Number: 5
-- Question Number: 5.2
-- Practical Title: Automated Audit Trail Using Triggers
-- PostgreSQL 15+

DROP SCHEMA IF EXISTS inventory_audit CASCADE;
CREATE SCHEMA inventory_audit;
SET search_path TO inventory_audit;

CREATE TABLE Product (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    stock INTEGER NOT NULL CHECK(stock >= 0),
    price NUMERIC(10,2) NOT NULL CHECK(price >= 0)
);

CREATE TABLE Product_Audit (
    audit_id BIGSERIAL PRIMARY KEY,
    product_id INTEGER NOT NULL,
    operation_type VARCHAR(10) NOT NULL,
    old_stock INTEGER,
    new_stock INTEGER,
    old_price NUMERIC(10,2),
    new_price NUMERIC(10,2),
    changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    changed_by TEXT NOT NULL DEFAULT CURRENT_USER
);

INSERT INTO Product VALUES (1,'Keyboard',20,900),(2,'Mouse',40,500);

CREATE OR REPLACE FUNCTION log_product_change()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP='UPDATE' THEN
        INSERT INTO Product_Audit(product_id,operation_type,old_stock,new_stock,
                                  old_price,new_price,changed_by)
        VALUES(OLD.product_id,'UPDATE',OLD.stock,NEW.stock,
               OLD.price,NEW.price,CURRENT_USER);
        RETURN NEW;
    ELSIF TG_OP='DELETE' THEN
        INSERT INTO Product_Audit(product_id,operation_type,old_stock,new_stock,
                                  old_price,new_price,changed_by)
        VALUES(OLD.product_id,'DELETE',OLD.stock,NULL,
               OLD.price,NULL,CURRENT_USER);
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$;

CREATE TRIGGER product_update_audit
AFTER UPDATE OF stock,price ON Product
FOR EACH ROW EXECUTE FUNCTION log_product_change();

CREATE TRIGGER product_delete_audit
AFTER DELETE ON Product
FOR EACH ROW EXECUTE FUNCTION log_product_change();

UPDATE Product SET stock=15,price=950 WHERE product_id=1;
DELETE FROM Product WHERE product_id=2;
SELECT * FROM Product_Audit ORDER BY audit_id;

-- Least-privilege role setup (requires a PostgreSQL account with CREATEROLE).
-- Run these statements as an administrator. If your lab account lacks permission,
-- comment out this role block and demonstrate grants using the lab administrator.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='inventory_admin') THEN
        CREATE ROLE inventory_admin;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='inventory_manager') THEN
        CREATE ROLE inventory_manager;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='read_only_auditor') THEN
        CREATE ROLE read_only_auditor;
    END IF;
END $$;

GRANT USAGE ON SCHEMA inventory_audit TO inventory_admin,inventory_manager,read_only_auditor;
GRANT SELECT,INSERT,UPDATE,DELETE ON Product TO inventory_admin;
GRANT SELECT,UPDATE ON Product TO inventory_manager;
GRANT SELECT ON Product,Product_Audit TO read_only_auditor;
GRANT USAGE,SELECT ON ALL SEQUENCES IN SCHEMA inventory_audit TO inventory_admin,inventory_manager;
REVOKE INSERT,UPDATE,DELETE ON Product_Audit FROM inventory_manager,read_only_auditor;

-- Expected permission demonstration when connected as the relevant role:
-- inventory_manager can update Product but cannot delete it.
-- read_only_auditor can read audit rows but cannot modify Product.
