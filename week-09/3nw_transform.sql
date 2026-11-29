\set ON_ERROR_STOP on

CREATE SCHEMA IF NOT EXISTS gold;

DROP TABLE IF EXISTS gold.fact_orders;
DROP TABLE IF EXISTS gold.dim_customer;
DROP TABLE IF EXISTS gold.dim_employee;
DROP TABLE IF EXISTS gold.dim_product;
DROP TABLE IF EXISTS gold.dim_shipper;
DROP TABLE IF EXISTS gold.dim_date;
DROP TABLE IF EXISTS gold.dim_time;

CREATE TABLE gold.dim_customer (
    customer_id    INT PRIMARY KEY,
    customer_name  VARCHAR(50) NOT NULL,
    country_name   VARCHAR(15),
    city_name      VARCHAR(20),
    postal_code    VARCHAR(10),
    address_name   VARCHAR(50)
);

CREATE TABLE gold.dim_employee (
    employee_id    INT PRIMARY KEY,
    first_name     VARCHAR(15) NOT NULL,
    last_name      VARCHAR(15) NOT NULL
);

CREATE TABLE gold.dim_product (
    product_id        INT PRIMARY KEY,
    product_name      VARCHAR(50) NOT NULL,
    product_unit      VARCHAR(25),
    category_id       INT,
    category_name     VARCHAR(25),
    supplier_id       INT,
    supplier_name     VARCHAR(50),
    supplier_address  VARCHAR(50),
    supplier_city     VARCHAR(20),
    supplier_country  VARCHAR(15)
);

CREATE TABLE gold.dim_shipper (
    shipper_id     INT PRIMARY KEY,
    shipper_name   VARCHAR(25) NOT NULL
);

CREATE TABLE gold.dim_date (
    date_id        INT PRIMARY KEY,
    full_date      DATE NOT NULL UNIQUE,
    day            INT NOT NULL,
    day_of_week    VARCHAR(15) NOT NULL,
    week           INT NOT NULL,
    month          INT NOT NULL,
    month_name     VARCHAR(15) NOT NULL,
    quarter        INT NOT NULL,
    quarter_label  VARCHAR(2) NOT NULL,
    year           INT NOT NULL
);

CREATE TABLE gold.dim_time (
    time_id        INT PRIMARY KEY,
    hour           INT NOT NULL,
    hour_12        VARCHAR(10) NOT NULL,
    minute         INT NOT NULL,
    seconds        INT NOT NULL,
    part_of_day    VARCHAR(20) NOT NULL
);

CREATE TABLE gold.fact_orders (
    order_detail_id INT PRIMARY KEY,
    order_id        INT NOT NULL,
    quantity        INT NOT NULL,
    price           NUMERIC(10, 2) NOT NULL,
    date_id         INT NOT NULL REFERENCES gold.dim_date (date_id),
    customer_id     INT NOT NULL REFERENCES gold.dim_customer (customer_id),
    employee_id     INT NOT NULL REFERENCES gold.dim_employee (employee_id),
    shipper_id      INT NOT NULL REFERENCES gold.dim_shipper (shipper_id),
    product_id      INT NOT NULL REFERENCES gold.dim_product (product_id),
    time_id         INT NOT NULL REFERENCES gold.dim_time (time_id)
);

CREATE INDEX ON gold.fact_orders (order_id);
CREATE INDEX ON gold.fact_orders (date_id);
CREATE INDEX ON gold.fact_orders (customer_id);
CREATE INDEX ON gold.fact_orders (employee_id);
CREATE INDEX ON gold.fact_orders (shipper_id);
CREATE INDEX ON gold.fact_orders (product_id);
CREATE INDEX ON gold.fact_orders (time_id);

BEGIN;

INSERT INTO gold.dim_customer (customer_id, customer_name, country_name, city_name, postal_code, address_name)
SELECT customer_id, customer_name, country, city, postal_code, address
FROM silver.stg_customers
ORDER BY customer_id;

INSERT INTO gold.dim_employee (employee_id, first_name, last_name)
SELECT employee_id, first_name, last_name
FROM silver.stg_employees
ORDER BY employee_id;

INSERT INTO gold.dim_product (
    product_id, product_name, product_unit,
    category_id, category_name,
    supplier_id, supplier_name, supplier_address, supplier_city, supplier_country
)
SELECT
    p.product_id, p.product_name, p.unit,
    c.category_id, c.category_name,
    s.supplier_id, s.supplier_name, s.address, s.city, s.country
FROM silver.stg_products p
    LEFT JOIN silver.stg_categories c ON c.category_id = p.category_id
    LEFT JOIN silver.stg_suppliers s  ON s.supplier_id = p.supplier_id
ORDER BY p.product_id;

INSERT INTO gold.dim_shipper (shipper_id, shipper_name)
SELECT shipper_id, shipper_name
FROM silver.stg_shippers
ORDER BY shipper_id;

INSERT INTO gold.dim_date (date_id, full_date, day, day_of_week, week, month, month_name, quarter, quarter_label, year)
SELECT DISTINCT
    TO_CHAR(order_date, 'YYYYMMDD')::INT,
    order_date::DATE,
    EXTRACT(DAY FROM order_date)::INT,
    TRIM(TO_CHAR(order_date, 'Day')),
    EXTRACT(WEEK FROM order_date)::INT,
    EXTRACT(MONTH FROM order_date)::INT,
    TRIM(TO_CHAR(order_date, 'Month')),
    EXTRACT(QUARTER FROM order_date)::INT,
    'Q' || EXTRACT(QUARTER FROM order_date)::INT,
    EXTRACT(YEAR FROM order_date)::INT
FROM silver.stg_orders
WHERE order_date IS NOT NULL
ORDER BY 1;

INSERT INTO gold.dim_time (time_id, hour, hour_12, minute, seconds, part_of_day)
SELECT DISTINCT
    EXTRACT(HOUR FROM order_date)::INT * 10000
      + EXTRACT(MINUTE FROM order_date)::INT * 100
      + EXTRACT(SECOND FROM order_date)::INT,
    EXTRACT(HOUR FROM order_date)::INT,
    TO_CHAR(order_date, 'HH12 AM'),
    EXTRACT(MINUTE FROM order_date)::INT,
    EXTRACT(SECOND FROM order_date)::INT,
    CASE
        WHEN EXTRACT(HOUR FROM order_date) < 6  THEN 'Night'
        WHEN EXTRACT(HOUR FROM order_date) < 12 THEN 'Morning'
        WHEN EXTRACT(HOUR FROM order_date) < 18 THEN 'Afternoon'
        ELSE 'Evening'
    END
FROM silver.stg_orders
WHERE order_date IS NOT NULL
ORDER BY 1;

INSERT INTO gold.fact_orders (
    order_detail_id, order_id, quantity, price,
    date_id, customer_id, employee_id, shipper_id, product_id, time_id
)
SELECT
    od.order_detail_id,
    od.order_id,
    od.quantity,
    p.price,
    TO_CHAR(o.order_date, 'YYYYMMDD')::INT,
    o.customer_id,
    o.employee_id,
    o.shipper_id,
    od.product_id,
    EXTRACT(HOUR FROM o.order_date)::INT * 10000
      + EXTRACT(MINUTE FROM o.order_date)::INT * 100
      + EXTRACT(SECOND FROM o.order_date)::INT
FROM silver.stg_order_details od
    JOIN silver.stg_orders o   ON o.order_id = od.order_id
    JOIN silver.stg_products p ON p.product_id = od.product_id
ORDER BY od.order_detail_id;

COMMIT;
