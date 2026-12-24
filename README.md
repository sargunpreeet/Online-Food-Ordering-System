# Online Food Ordering System

A MySQL database for a restaurant. The [SQL script](./dbmsproject.sql) creates five tables, loads two sample orders and returns an itemized receipt for each customer.

## Data model

```mermaid
erDiagram
    Customer |o--o{ CustomerOrder : places
    CustomerOrder |o--o{ OrderDetail : contains
    FoodItem |o--o{ OrderDetail : appears_in
    FoodCategory |o--o{ FoodItem : groups
```

`OrderDetail` connects an order to a menu item and records the quantity. One order can contain multiple items, and the same item can appear in many orders.

## Run the example

Use a local MySQL server and the `mysql` command-line client. The account needs permission to create a database, tables and a stored procedure. Start on an instance where `FoodOrderingSystem` does not already exist.

```sh
git clone https://github.com/sargunpreeet/Online-Food-Ordering-System.git
cd Online-Food-Ordering-System
mysql -u your_mysql_user -p
```

Replace `your_mysql_user` with your local username. At the MySQL prompt, run the script once.

```sql
SOURCE dbmsproject.sql
```

The final query returns three line items. Two coffees and one burger belong to the first order. Two pizzas belong to the second.

## Calculate totals per order

Run this query in the same session to turn the itemized receipts into order totals.

```sql
SELECT o.OrderID, c.CustomerName, o.Status,
       SUM(d.Quantity * i.Price) AS OrderTotal
FROM CustomerOrder AS o
JOIN Customer AS c ON c.CustomerID = o.CustomerID
JOIN OrderDetail AS d ON d.OrderID = o.OrderID
JOIN FoodItem AS i ON i.ItemID = d.ItemID
GROUP BY o.OrderID, c.CustomerName, o.Status
ORDER BY o.OrderID;
```

| OrderID | CustomerName | Status | OrderTotal |
| ---: | --- | --- | ---: |
| 1 | John Doe | Pending | 10.00 |
| 2 | Jane Smith | Pending | 16.00 |

## Update delivery status

The stored procedure uses a cursor to mark **every pending order** as delivered. Run it on the sample database to see the change.

```sql
CALL UpdateOrderStatuses();
SELECT OrderID, Status FROM CustomerOrder ORDER BY OrderID;
```

Both sample orders now show `Delivered`. Calling the procedure again skips the delivered rows.

## Design trade-off

The query uses the current menu price. A menu price change will affect totals for past orders. A production order system would also store the unit price at checkout on each order line.
