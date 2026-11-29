\set ON_ERROR_STOP on
\encoding UTF8

CREATE SCHEMA IF NOT EXISTS bronze;

CREATE TABLE IF NOT EXISTS bronze.categories (
    categoryid    INT,
    categoryname  VARCHAR(100),
    description   TEXT,
    _source_file  TEXT DEFAULT 'categories.csv',
    _loaded_at    TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.customers (
    customerid    INT,
    customername  VARCHAR(100),
    contactname   VARCHAR(100),
    address       VARCHAR(200),
    city          VARCHAR(100),
    postalcode    VARCHAR(20),
    country       VARCHAR(100),
    _source_file  TEXT DEFAULT 'customers.csv',
    _loaded_at    TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.employees (
    employeeid    INT,
    lastname      VARCHAR(100),
    firstname     VARCHAR(100),
    birthdate     DATE,
    photo         VARCHAR(200),
    notes         TEXT,
    _source_file  TEXT DEFAULT 'employees.csv',
    _loaded_at    TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.suppliers (
    supplierid    INT,
    suppliername  VARCHAR(100),
    contactname   VARCHAR(100),
    address       VARCHAR(200),
    city          VARCHAR(100),
    postalcode    VARCHAR(20),
    country       VARCHAR(100),
    phone         VARCHAR(50),
    _source_file  TEXT DEFAULT 'suppliers.csv',
    _loaded_at    TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.shippers (
    shipperid     INT,
    shippername   VARCHAR(100),
    phone         VARCHAR(50),
    _source_file  TEXT DEFAULT 'shippers.csv',
    _loaded_at    TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.products (
    productid     INT,
    productname   VARCHAR(100),
    supplierid    INT,
    categoryid    INT,
    unit          VARCHAR(100),
    price         NUMERIC(10, 2),
    _source_file  TEXT DEFAULT 'products.csv',
    _loaded_at    TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.orders (
    orderid       INT,
    customerid    INT,
    employeeid    INT,
    orderdate     TIMESTAMP,
    shipperid     INT,
    _source_file  TEXT DEFAULT 'orders.csv',
    _loaded_at    TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.orderdetails (
    orderdetailid INT,
    orderid       INT,
    productid     INT,
    quantity      INT,
    _source_file  TEXT DEFAULT 'orderdetails.csv',
    _loaded_at    TIMESTAMPTZ DEFAULT now()
);

BEGIN;

TRUNCATE
    bronze.categories,
    bronze.customers,
    bronze.employees,
    bronze.suppliers,
    bronze.shippers,
    bronze.products,
    bronze.orders,
    bronze.orderdetails;

\COPY bronze.categories (categoryid, categoryname, description) FROM 'data/categories.csv' WITH (FORMAT CSV, DELIMITER ';', HEADER TRUE)
\COPY bronze.customers (customerid, customername, contactname, address, city, postalcode, country) FROM 'data/customers.csv' WITH (FORMAT CSV, DELIMITER ';', HEADER TRUE)
\COPY bronze.employees (employeeid, lastname, firstname, birthdate, photo, notes) FROM 'data/employees.csv' WITH (FORMAT CSV, DELIMITER ';', HEADER TRUE)
\COPY bronze.suppliers (supplierid, suppliername, contactname, address, city, postalcode, country, phone) FROM 'data/suppliers.csv' WITH (FORMAT CSV, DELIMITER ';', HEADER TRUE)
\COPY bronze.shippers (shipperid, shippername, phone) FROM 'data/shippers.csv' WITH (FORMAT CSV, DELIMITER ';', HEADER TRUE)
\COPY bronze.products (productid, productname, supplierid, categoryid, unit, price) FROM 'data/products.csv' WITH (FORMAT CSV, DELIMITER ';', HEADER TRUE)
\COPY bronze.orders (orderid, customerid, employeeid, orderdate, shipperid) FROM 'data/orders.csv' WITH (FORMAT CSV, DELIMITER ';', HEADER TRUE)
\COPY bronze.orderdetails (orderdetailid, orderid, productid, quantity) FROM 'data/orderdetails.csv' WITH (FORMAT CSV, DELIMITER ';', HEADER TRUE)

COMMIT;