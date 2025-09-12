-- ======================================================
-- Online Food Ordering System
-- Author: Your Name
-- Description: SQL script to manage food orders for a restaurant.
-- Features:
--   - Manage food items and categories
--   - Record customer orders
--   - Track order status
--   - Example cursor procedure
--   - Sample data and queries
-- ======================================================

-- 1. Create the database
CREATE DATABASE FoodOrderingSystem;
USE FoodOrderingSystem;

-- 2. Table: Food categories
CREATE TABLE FoodCategory (
    CategoryID INT AUTO_INCREMENT PRIMARY KEY,
    CategoryName VARCHAR(100) NOT NULL
);

-- 3. Table: Food items
CREATE TABLE FoodItem (
    ItemID INT AUTO_INCREMENT PRIMARY KEY,
    ItemName VARCHAR(100) NOT NULL,
    Price DECIMAL(10, 2) NOT NULL,
    CategoryID INT,
    FOREIGN KEY (CategoryID) REFERENCES FoodCategory(CategoryID)
);

-- 4. Table: Customers
CREATE TABLE Customer (
    CustomerID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    PhoneNumber VARCHAR(15) UNIQUE NOT NULL
);

-- 5. Table: Orders
CREATE TABLE CustomerOrder (
    OrderID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT,
    OrderDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Status VARCHAR(20) DEFAULT 'Pending',
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);

-- 6. Table: Order details
CREATE TABLE OrderDetail (
    OrderDetailID INT AUTO_INCREMENT PRIMARY KEY,
    OrderID INT,
    ItemID INT,
    Quantity INT NOT NULL,
    FOREIGN KEY (OrderID) REFERENCES CustomerOrder(OrderID),
    FOREIGN KEY (ItemID) REFERENCES FoodItem(ItemID)
);

-- ======================================================
-- Cursor Example: Update order statuses to 'Delivered'
-- ======================================================
DELIMITER $$

CREATE PROCEDURE UpdateOrderStatuses()
BEGIN
    DECLARE oID INT;
    DECLARE done INT DEFAULT FALSE;

    -- Cursor to select all pending orders
    DECLARE cur CURSOR FOR 
        SELECT OrderID FROM CustomerOrder WHERE Status = 'Pending';

    -- Handler for when no more rows are found
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    OPEN cur;

    read_loop: LOOP
        FETCH cur INTO oID;
        IF done THEN
            LEAVE read_loop;
        END IF;

        -- Update order status
        UPDATE CustomerOrder 
        SET Status = 'Delivered' 
        WHERE OrderID = oID;
    END LOOP;

    CLOSE cur;
END$$

DELIMITER ;

-- ======================================================
-- Insert Sample Data
-- ======================================================
INSERT INTO FoodCategory (CategoryName) VALUES 
('Beverages'), 
('Snacks'), 
('Main Course');

INSERT INTO FoodItem (ItemName, Price, CategoryID) VALUES
('Coffee', 2.50, 1),
('Tea', 1.50, 1),
('Burger', 5.00, 2),
('Pizza', 8.00, 3);

INSERT INTO Customer (CustomerName, PhoneNumber) VALUES
('John Doe', '1234567890'),
('Jane Smith', '0987654321');

INSERT INTO CustomerOrder (CustomerID) VALUES 
(1), (2);

INSERT INTO OrderDetail (OrderID, ItemID, Quantity) VALUES
(1, 1, 2),   -- 2 Coffees for Order 1
(1, 3, 1),   -- 1 Burger for Order 1
(2, 4, 2);   -- 2 Pizzas for Order 2

-- ======================================================
-- Example Query: Get all orders with customer and item details
-- ======================================================
SELECT 
    CO.OrderID, 
    C.CustomerName, 
    FI.ItemName, 
    OD.Quantity, 
    (FI.Price * OD.Quantity) AS TotalPrice
FROM CustomerOrder CO
JOIN Customer C ON CO.CustomerID = C.CustomerID
JOIN OrderDetail OD ON CO.OrderID = OD.OrderID
JOIN FoodItem FI ON OD.ItemID = FI.ItemID;
