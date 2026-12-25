-- Synthetic demonstration fixture for the Swiggy SQL learning project.
-- These rows were created for reproducibility. They are NOT the original
-- course dataset and contain no real Swiggy customer or operational data.
-- This script uses a separate database and never drops or changes SwiggyDB.
-- Rerunning preserves existing rows with the same primary keys; it does not
-- reset user edits. demo/verify.sql detects a fixture that has been changed.

CREATE DATABASE IF NOT EXISTS SwiggyPortfolioDemo CHARACTER SET utf8mb4;
USE SwiggyPortfolioDemo;

CREATE TABLE IF NOT EXISTS customers (
    customer_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    city VARCHAR(60) NOT NULL
);

CREATE TABLE IF NOT EXISTS restaurants (
    restaurant_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    city VARCHAR(60) NOT NULL,
    rating DECIMAL(2,1) NOT NULL
);

CREATE TABLE IF NOT EXISTS orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    restaurant_id INT NOT NULL,
    order_date DATETIME NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    status VARCHAR(30) NOT NULL,
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id),
    CONSTRAINT fk_orders_restaurant FOREIGN KEY (restaurant_id)
        REFERENCES restaurants(restaurant_id)
);

CREATE TABLE IF NOT EXISTS deliverypartners (
    partner_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS orderdelivery (
    order_id INT PRIMARY KEY,
    partner_id INT NOT NULL,
    CONSTRAINT fk_orderdelivery_order FOREIGN KEY (order_id)
        REFERENCES orders(order_id),
    CONSTRAINT fk_orderdelivery_partner FOREIGN KEY (partner_id)
        REFERENCES deliverypartners(partner_id)
);

CREATE TABLE IF NOT EXISTS deliveryupdates (
    update_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    status VARCHAR(30) NOT NULL,
    updated_at DATETIME NOT NULL,
    CONSTRAINT fk_deliveryupdates_order FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
);

INSERT INTO customers (customer_id, name, city) VALUES
    (1, 'Asha Rao', 'Delhi'),
    (2, 'Bharat Singh', 'Delhi'),
    (3, 'Chitra Shah', 'Mumbai'),
    (4, 'Dev Mehta', 'Mumbai'),
    (5, 'Esha Jain', 'Jaipur'),
    (6, 'Farhan Ali', 'Jaipur'),
    (7, 'Gauri Das', 'Delhi'),
    (8, 'Hari Nair', 'Mumbai')
ON DUPLICATE KEY UPDATE customer_id = customers.customer_id;

INSERT INTO restaurants (restaurant_id, name, city, rating) VALUES
    (101, 'Delhi Kitchen', 'Delhi', 4.6),
    (102, 'Mumbai Meals', 'Mumbai', 4.2),
    (103, 'Coastal Bowl', 'Mumbai', 4.6),
    (104, 'Jaipur Spice', 'Jaipur', 4.4),
    (105, 'City Cafe', 'Delhi', 4.1),
    (106, 'New Table', 'Jaipur', 3.9)
ON DUPLICATE KEY UPDATE restaurant_id = restaurants.restaurant_id;

INSERT INTO orders
    (order_id, customer_id, restaurant_id, order_date, total_amount, status)
VALUES
    (1001, 1, 101, '2026-04-01 12:00:00', 300.00, 'Completed'),
    (1002, 1, 101, '2026-04-10 18:00:00', 400.00, 'Completed'),
    (1003, 1, 105, '2026-04-10 19:00:00', 200.00, 'Completed'),
    (1004, 1, 101, '2026-04-20 13:00:00', 500.00, 'Completed'),
    (1005, 2, 101, '2026-04-05 12:00:00', 250.00, 'Completed'),
    (1006, 2, 105, '2026-04-25 12:00:00', 150.00, 'Cancelled'),
    (1007, 3, 102, '2026-04-02 12:00:00', 350.00, 'Completed'),
    (1008, 3, 103, '2026-04-12 12:00:00', 450.00, 'Completed'),
    (1009, 3, 102, '2026-04-22 12:00:00', 250.00, 'Completed'),
    (1010, 4, 102, '2026-04-02 13:00:00', 500.00, 'Completed'),
    (1011, 4, 103, '2026-04-15 12:00:00', 600.00, 'Completed'),
    (1012, 4, 102, '2026-04-30 12:00:00', 300.00, 'Completed'),
    (1013, 5, 104, '2026-03-15 12:00:00', 700.00, 'Completed'),
    (1014, 5, 104, '2026-04-18 12:00:00', 400.00, 'Completed'),
    (1015, 6, 104, '2026-04-21 12:00:00', 200.00, 'Pending'),
    (1016, 6, 104, '2026-04-28 12:00:00', 500.00, 'Completed')
ON DUPLICATE KEY UPDATE order_id = orders.order_id;

INSERT INTO deliverypartners (partner_id, name) VALUES
    (201, 'Ravi'),
    (202, 'Neha'),
    (203, 'Karan'),
    (204, 'Meera')
ON DUPLICATE KEY UPDATE partner_id = deliverypartners.partner_id;

INSERT INTO orderdelivery (order_id, partner_id) VALUES
    (1001, 201), (1002, 202), (1003, 203), (1004, 202),
    (1005, 201), (1006, 203), (1007, 201), (1008, 202),
    (1009, 203), (1010, 201), (1011, 202), (1012, 203),
    (1013, 201), (1014, 202), (1015, 203), (1016, 201)
ON DUPLICATE KEY UPDATE order_id = orderdelivery.order_id;

-- Order 1001 deliberately has two Delivered events. Q10 must count
-- distinct orders, rather than counting each status event as a delivery.
INSERT INTO deliveryupdates (update_id, order_id, status, updated_at) VALUES
    (9001, 1001, 'Picked up', '2026-04-01 12:10:00'),
    (9002, 1001, 'Delivered', '2026-04-01 12:40:00'),
    (9003, 1001, 'Delivered', '2026-04-01 12:41:00'),
    (9004, 1002, 'Delivered', '2026-04-10 18:40:00'),
    (9005, 1003, 'Delivered', '2026-04-10 19:40:00'),
    (9006, 1004, 'Delivered', '2026-04-20 13:40:00'),
    (9007, 1005, 'Delivered', '2026-04-05 12:40:00'),
    (9008, 1006, 'Cancelled', '2026-04-25 12:05:00'),
    (9009, 1007, 'Delivered', '2026-04-02 12:40:00'),
    (9010, 1008, 'Delivered', '2026-04-12 12:40:00'),
    (9011, 1009, 'Delivered', '2026-04-22 12:40:00'),
    (9012, 1010, 'Delivered', '2026-04-02 13:40:00'),
    (9013, 1011, 'Delivered', '2026-04-15 12:40:00'),
    (9014, 1012, 'Delivered', '2026-04-30 12:40:00'),
    (9015, 1013, 'Delivered', '2026-03-15 12:40:00'),
    (9016, 1014, 'Delivered', '2026-04-18 12:40:00'),
    (9017, 1015, 'Dispatched', '2026-04-21 12:10:00'),
    (9018, 1016, 'Delivered', '2026-04-28 12:40:00')
ON DUPLICATE KEY UPDATE update_id = deliveryupdates.update_id;

SELECT 'Synthetic fixture ready in SwiggyPortfolioDemo; SwiggyDB unchanged.' AS demo_status;
