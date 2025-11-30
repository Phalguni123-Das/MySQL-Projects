create database e_commerce_company;
use e_commerce_company;

-- Problem Statement 1: Analyze the Data - Describe the Tables 1. Customers,2. Products,3. Orders,4. OrderDetails
Desc customers;
Desc orderdetails;
Desc orders;
Desc products;

-- Analysis: I found so many blank columns in all four tables
-- We have 2 options
-- 1. Drop all Unknown Columns from each table
-- or 2. Create a new table using required column and then rename the tables

Create Table new_customers (
select customer_id,name,location from customers);

Drop Table customers;
Rename table new_customers to customers;

Create Table new_orderdetails (
select order_id,product_id,quantity,price_per_unit from orderdetails);

Drop Table orderdetails;
Rename table new_orderdetails to orderdetails;

Create Table new_orders (
select order_id,order_date,customer_id,total_amount from orders);

Drop Table orders;
Rename table new_orders to orders;

Create Table new_products (
select product_id,name,category,price from products);

Drop Table products;
Rename table new_products to products;

-- Creation of Four tables without unknown columns
-- Lets Describe again

Desc customers;
Desc orderdetails;
Desc orders;
Desc products;

-- Task 2:Identify the top 3 cities with the highest number of customers to determine key markets for targeted marketing and logistic optimization.
-- Hint:
--    Use the “Customers” Table.
--    Return the result table limited to top 3 locations in descending order
-- Question:As per the last query's result, Which of the cities must be focused as a part of marketing strategies?

Select location,Count(Customer_id) as number_of_customers
From Customers 
Group By 1
Order By 2 Desc
Limit  3;
-- Answer : As per the last query's result,Delhi,Chennai,Jaipur cities must be focused as a part of marketing strategies.

/* Problem Statement 3 :Determine the distribution of customers by the number of orders placed. This insight will help in segmenting customers into one-time buyers, 
occasional shoppers, and regular customers for tailored marketing strategies.
Hint:
	Use the “Orders” table.
	Return the result table which helps you to segment customers on the basis of the number of orders in ascending order.
	Consider the following:
			1- One-time buyer
            2-4 - Occasionally buyer
            >4 -Regular customer
*/
Select Customer_id,count(order_id) as Total_No_of_Orders,
case
when count(order_id)=1 then 'One-time buyer'
when count(order_id)>=2 and count(order_id)<=4 then 'Ocassionally Buyers'
when count(order_id)>4 then 'Regular Customer'
end as customer_type
From orders
Group By customer_id
order by count(order_id) Desc;

-- Problem Solution --
-- Solution No 1
Select No_of_Orders as NumberOfOrders,count(customer_id) as CustomerCount
from( Select Customer_id,count(order_id) as No_of_Orders
From orders
Group By customer_id
)as s
Group by No_of_Orders
Order by No_of_Orders;

-- Solution No 2
with Temp as
(
    Select customer_id,count(Order_id) as Numberoforders 
    from orders
    group by customer_id
)
select NumberofOrders,
          Count(Customer_id) as CustomerCount
from Temp
group by 1
order by 1 asc;
-- We found as the Order No increases then count of customer decreases
-- The e-company experience mostly occasional buyers
/*Problem Statement 4:
Identify products where the average purchase quantity per order is 2 but with a high total revenue, suggesting premium product trends.
Hint:
	Use “OrderDetails”.
	Return the result table which includes average quantity and the total revenue in descending order.
*/
Select Product_id,
avg(Quantity) as AvgQuantity,
sum(Quantity*Price_per_unit) as TotalRevenue
from orderdetails
group by Product_id
having avg(Quantity)=2
order by sum(Quantity*Price_per_unit) desc;

-- Product 1 shows highest revenue among two
-- with out avgquantity=2,product 2 has highest revenue and 8 has the lowest
/* For each product category, calculate the unique number of customers purchasing from it. 
This will help understand which categories have wider appeal across the customer base.
Hint:
	Use the “Products”, “OrderDetails” and “Orders” table.
	Return the result table which will help you count the unique number of customers in descending order.
*/
Select P.category,count(Distinct O.Customer_id) as unique_customers
from Products P 
join Orderdetails OD 
on P.Product_id=OD.product_id
join Orders O 
on OD.Order_id=O.order_id
group by 1
order by 2 desc;

/*Problem Statement 5:
Analyze the month-on-month percentage change in total sales to identify growth trends.
*/
with temp as
(
    Select Date_format(order_date,'%Y-%m') as Month,
               sum(total_amount) as TotalSales
    from orders
    group by Month
),
temp2 as
(
    select Month,
    TotalSales,
    Lag(TotalSales) over(order by Month) as Previous
    from temp
)
Select Month,
        TotalSales,
        round((TotalSales-Previous)*100/Previous,2) as PercentChange
        from temp2
        order by round((TotalSales-Previous)*100/Previous,2) Desc;
-- In July-2023 there was a huge surge in total sales as compared to previous month.
-- In Feb-2024  there was a huge decline in total sales as compare to previous month.
-- from overall data there is no trend in fluctutaion in total sales.

/* Problem Statement 6:
Examine how the average order value changes month-on-month. Insights can guide pricing and promotional strategies to enhance order value.
*/

WITH temp AS (
    SELECT 
        DATE_FORMAT(order_date, '%Y-%m') AS Month,
        ROUND(AVG(total_amount),2) AS AvgOrderValue
    FROM orders
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT 
    Month,
    AvgOrderValue,
    ROUND(
        AvgOrderValue - LAG(AvgOrderValue) OVER (ORDER BY Month), 
        2
    ) AS ChangeInValue
FROM temp
ORDER BY ChangeInValue DESC;

-- Highest change in Average order value is in Dec-2023


-- Problem statement 7
-- Based on sales data, identify products with the fastest turnover rates, suggesting high demand and the need for frequent restocking.

SELECT Product_id,
            COUNT(order_id) as SalesFrequency
            FROM OrderDetails
            GROUP BY Product_id
            ORDER BY COUNT(order_id) DESC
            LIMIT 5;
-- Product with Product_id 7 has the highest potential and need to be restocked

/* Problem Statement 8:
List products purchased by less than 40% of the customer base, indicating potential mismatches between inventory and customer interest.
Hint:
	Use the “Products”, “Orders”, “OrderDetails” and “Customers” table.
	Return the result table which will help you get the product names along with the count of unique customers who belong to the lower 40% of the customer pool.
*/

SELECT 
	P.Product_id,
	P.Name,
    COUNT(Distinct O.Customer_id) as UniqueCustomerCount
FROM Products P 
    JOIN OrderDetails OD 
        ON P.Product_id=OD.Product_id
    JOIN Orders O
         ON OD.order_id=O.order_id
GROUP BY P.Product_id,P.Name,P.Price
HAVING UniqueCustomerCount<(SELECT 
                            COUNT(Distinct Customer_id)*0.4
                            FROM Customers
);
--
--
/*Problem statement 9:
Evaluate the month-on-month growth rate in the customer base to understand the effectiveness of marketing campaigns and market expansion efforts.
Hint:
	Use the “Orders” table.
	Return the result table which will help you get the count of the number of customers who made the first purchase on monthly basis.
	The resulting table should be ascendingly ordered according to the month.
*/
 WITH FirstPurchase AS (
    SELECT 
        customer_id,
        DATE_FORMAT(MIN(order_date), '%Y-%m') AS FirstPurchaseMonth
    FROM Orders
    GROUP BY customer_id
)
SELECT 
    FirstPurchaseMonth,
    COUNT(customer_id) AS TotalNewCustomers
FROM FirstPurchase
GROUP BY FirstPurchaseMonth
ORDER BY FirstPurchaseMonth;
-- in April 2023 more new customers connected with the company
/*Problem statement 10:
Identify the months with the highest sales volume, aiding in planning for stock levels, marketing efforts, and staffing in anticipation of peak demand periods.
Hint:
	Use the “Orders” table.
	Return the result table which will help you get the month (YYYY-MM) and the Total sales made by the company limiting to top 3 months.
	The resulting table should be in descending order suggesting the highest sales month.
    */
SELECT
   DATE_FORMAT(order_date, '%Y-%m')  as Month,
   Sum(total_amount) as TotalSales
From Orders 
Group By  DATE_FORMAT(order_date, '%Y-%m')
Order By  Sum(total_amount) DESC
Limit 3;     
-- In Sep-2023 total sales is higest so they will nedd more staff and need more restocking.

  