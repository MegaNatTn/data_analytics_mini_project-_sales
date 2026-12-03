use fashion_retail;

-- Stage 1: Data Exploration

-- Q1: Product Name, Brand, Category, and Unit Price
-- All products sorted by Brand (Asc) and by Unit Price (Desc)
select Product_Name, Brand, Category, Unit_Price from products
order by Brand, Unit_Price desc;

-- Q2: Unique Customer Segments
select distinct Customer_Segment from customers;

-- Q3: Order ID, Order Date, Sales Channel, and Unit Price
-- All orders from the website, 20 most recent orders
select Order_ID, Order_Date, Sales_Channel, Unit_Price from sales
where Sales_Channel = 'Website'
order by Order_Date desc limit 20;

-- Q4: First Name, Last Name, City, and Join Date
-- All premium customers joining after 1st January 2022 from recent to oldest.
select First_Name, Last_Name, City, Join_Date from customers
where Customer_Segment = 'Premium' and Join_Date > '2022-01-01'
order by Join_Date desc;

-- Q5: Return ID, Return Reason, Return Status, and Refund Amount
-- All refunded returns with more than £100 refund amount sorted by Refund Amount (Desc)
select Return_ID, Return_Reason, Return_Status, Refund_Amount from returns
where Refund_Amount > 100 and Return_Status = 'Refunded'
order by Refund_Amount desc;

-- Stage 2: Business Analysis

-- Sales Performance

-- Q6: Total Orders, Total Revenue, Avergage Order Value of 3 years (2022-2024)
select count(Order_ID) as Total_Orders,
sum((Unit_Price * Quantity) - Discount) as Total_Revenue,
avg((Unit_Price * Quantity) - Discount) as Avg_Order_Value from sales;

-- Q7: Total Orders, Total Revenue by Year (2022, 2023, 2024)
select case
when year(Order_Date) = 2022 then '2022'
when year(Order_Date) = 2023 then '2023'
else '2024'
end as Year,
count(Order_ID) as Total_Orders,
sum((Unit_Price * Quantity) - Discount) as Total_Revenue from sales
group by Year order by Year;

-- Q8: Total Orders, Total Revenue by Sales Channel sorted by Total Revenue (Desc)
select Sales_Channel, count(Order_ID) as Total_Orders,
sum((Unit_Price * Quantity) - Discount) as Total_Revenue from sales
group by Sales_Channel order by Total_Revenue desc;

-- Q9: Total Revenue by Year and Sales Channel sorted by Year and Revenue (Desc)
SELECT
Sales_Channel,
SUM(CASE WHEN YEAR(Order_Date) = 2022 THEN (Unit_Price * Quantity) -
Discount ELSE 0 END) AS Revenue_2022,
SUM(CASE WHEN YEAR(Order_Date) = 2023 THEN (Unit_Price * Quantity) -
Discount ELSE 0 END) AS Revenue_2023,
SUM(CASE WHEN YEAR(Order_Date) = 2024 THEN (Unit_Price * Quantity) -
Discount ELSE 0 END) AS Revenue_2024
FROM sales
GROUP BY Sales_Channel
ORDER BY Revenue_2024 DESC;

-- Product Performance

-- Q10: Total Revenue, Total Units Sold by Product Category sorted by Total Revenue (Desc)
select p.Category, sum(s.Quantity) as Total_Units_Sold,
sum((s.Unit_Price * s.Quantity) - s.Discount) as Total_Revenue from sales s
inner join products p on s.Product_ID = p.Product_ID
group by p.Category order by Total_Revenue desc;

-- Q11: Top 10 best selling products by total revenue
-- Product Name, Brand, Category, Total Units Sold, Total revenue sorted by Total Revenue (Desc)
select p.Product_Name, p.Brand, p.Category, sum(s.Quantity) as Total_Units_Sold,
sum((s.Unit_Price * s.Quantity) - s.Discount) as Total_Revenue from sales s
inner join products p on s.Product_ID = p.Product_ID
group by p.Product_Name, p.Brand, p.Category order by Total_Revenue desc limit 10;

-- Q12: Total Revenue by Brand (only Brand with over £100,000 Revenue) sorted by Total Revenue (Desc)
select p.Brand, sum((s.Unit_Price * s.Quantity) - s.Discount) as Total_Revenue from sales s
inner join products p on s.Product_ID = p.Product_ID
group by p.Brand having Total_Revenue > 100000 order by Total_Revenue desc;

-- Q13: Product Price Band
-- Budget for products under £25
-- Mid Range for products between £25 and £49.99
-- Premium for products between £50 and £79.99
-- Luxury for products £80 and above
-- Price band, Total Products, Average Unit Price sorted by Average Unit Price (Desc)
select case
when Unit_Price < 25 then 'Budget'
when Unit_Price < 50 then 'Mid Range'
when Unit_Price < 80 then 'Premium'
else 'Luxury'
end as Price_Band,
count(Product_ID) as Total_Products,
avg(Unit_Price) as Avg_Unit_Price from products
group by Price_Band order by Avg_Unit_Price desc;

-- Customer and Regional Insights

-- Q14: Total Revenue, Total Orders, Average Order Value by Customer Segment sorted by Total Revenue (Desc)
select c.Customer_Segment, sum((s.Unit_Price * s.Quantity) - s.Discount) as Total_Revenue,
count(s.Order_ID) as Total_Orders,
avg((s.Unit_Price * s.Quantity) - s.Discount) as Avg_Order_Value from sales s
inner join customers c on s.Customer_ID = c.Customer_ID
Group by c.Customer_Segment order by Total_Revenue desc;

-- Q15: Top 10 customers by Total Revenue
-- First Name, Last Name, City, Customer Segment, Total Orders, Total Revenue sorted by Total Revenue (Desc)
select c.First_Name, c.Last_Name, c.City, c.Customer_Segment,
count(s.Order_ID) as Total_Orders,
sum((s.Unit_Price * s.Quantity) - s.Discount) as Total_Revenue from sales s
inner join customers c on s.Customer_ID = c.Customer_ID
group by c.First_Name, c.Last_Name, c.City, c.Customer_Segment
order by Total_Revenue desc limit 10;

-- Q16: Total Revenue, Total Orders by Region sorted by Total Revenue (Desc)
select r.Region_Name, count(s.Order_ID) as Total_Orders,
sum((s.Unit_Price * s.Quantity) - s.Discount) as Total_Revenue from sales s
inner join regions r on s.Region_ID = r.Region_ID
group by r.Region_Name order by Total_Revenue desc;

-- Q17: Customer Tenure 
-- Long Standing for customers who joined before 2020
-- Established for customers who joined between 2020 and 2021
-- Recent for customers who joined in 2022 or later
-- Customer Tenure, Total Customers, Total Orders, Total Revenue sorted by Total Revenue (Desc)
select case
when year(Join_Date) < 2020 then 'Long'
when year(Join_Date) < 2022 then 'Established'
else 'Recent'
end as Customer_Tenure,
count(distinct(c.Customer_ID)) as Total_Customers,
count(s.Order_ID) as Total_Orders,
sum((s.Unit_Price * s.Quantity) - s.Discount) as Total_Revenue from sales s
inner join customers c on s.Customer_ID = c.Customer_ID
group by Customer_Tenure order by Total_Revenue desc;

-- Salesperson Performance

-- Q18: Total Revenue, Total Orders for each salesperson
-- First Name, Last Name, Team, Total Revenue, Total Orders sorted by Total Revenue (Desc)
select sp.First_Name, sp.Last_Name, sp.Team, count(s.Order_ID) as Total_Orders,
sum((s.Unit_Price * s.Quantity) - s.Discount) as Total_Revenue from sales s
inner join salespersons sp on s.Salesperson_ID = sp.Salesperson_ID
group by sp.First_Name, sp.Last_Name, sp.Team order by Total_Revenue desc;

-- Q19: Total Revenue, Total Orders by Salesperson Team sorted by Total Revenue (Desc)
select sp.Team, count(s.Order_ID) as Total_Orders,
sum((s.Unit_Price * s.Quantity) - s.Discount) as Total_Revenue from sales s
inner join salespersons sp on s.Salesperson_ID = sp.Salesperson_ID
group by sp.Team order by Total_Revenue desc;

-- Q20: Salesperson Tier
-- Top Performer if their total revenue is above £40,000
-- Strong Performer if their total revenue is between £30,000 and £39,999
-- Developing if their total revenue is below £30,000 
-- Performance Tier, Total Salespeople, Total Revenue sorted by Total Revenue (Desc)
select Performance_Tier, count(Salesperson_ID) as Total_Salespeople,
sum(Total_Revenue) as Tier_Revenue from
(select sp.Salesperson_ID, sum((s.Unit_Price * s.Quantity) - s.Discount) as Total_Revenue, case
when sum((s.Unit_Price * s.Quantity) - s.Discount) < 30000 then 'Developing'
when sum((s.Unit_Price * s.Quantity) - s.Discount) < 40000 then 'Strong Performer'
else 'Top Performer'
end as Performance_Tier from sales s
inner join salespersons sp on s.Salesperson_ID = sp.Salesperson_ID
group by sp.Salesperson_ID) as Salesperson_Revenue
group by Performance_Tier order by Tier_Revenue desc;