use salesdb;
select * from sales_data;

/* Question 1: Calculate the total sales, total profit, and overall profit margin 
percentage for each region, ordered from highest to lowest total profit. */

Select 
	Region,
    sum(Sales) AS Total_Sales,
    sum(Profit) AS Total_Profite,
    Round(sum(Profit) / sum(Sales) * 100 , 2) AS Profit_Margin_Pct
From sales_data
Group By Region
Order By Total_Profite Desc;

/* Question 2: Identify the highest revenue-generating product within each region. */

With RegionalProductSales AS (
	Select
		Region,
        Product,
        SUM(Sales) AS Total_Sales,
        RANK() OVER(PARTITION BY Region ORDER BY SUM(Sales) DESC) AS rnk
	FROM sales_data
    Group BY Region, Product
    )
Select Region, Product, Total_Sales From
RegionalProductSales;


/* Question 3: Find the monthly total sales across 2023 and 2024, and calculate the percentage growth compared to the previous month. */

WITH MonthlySales AS (
	SELECT
		Year,
        Month,
        Sum(Sales) AS Current_Month_Sales
        From sales_data
        Group BY Year, Month
)
SELECT 
    Year,
    Month,
    Current_Month_Sales,
    LAG(Current_Month_Sales) OVER (ORDER BY Year, Month) AS Previous_Month_Sales,
    ROUND(
        ((Current_Month_Sales - LAG(Current_Month_Sales) OVER (ORDER BY Year, Month)) / 
        LAG(Current_Month_Sales) OVER (ORDER BY Year, Month)) * 100, 2
    ) AS MoM_Growth_Pct
FROM MonthlySales;

/* Question 4: Categorize customers who have placed at least 40 orders into 'High Profit' (Total Profit > ₹4,50,000) and 'Standard' tiers. */

Select 
	Customer,
    COUNT(Order_ID) AS Total_Order,
    SUM(Sales) AS Total_Spent,
    SUM(Profit) AS Total_Profit,
    CASE
		WHEN SUM(Profit) > 450000 THEN 'High Profit'
        ELSE 'Standard'
	END AS Customer_Tier
from sales_data
Group BY Customer
Having COUNT(Order_ID) >=40
Order By Total_Profit;


/* Question: Retrieve all orders where the profit earned was higher than the overall average profit of that specific product category. */

Select
s1.Order_ID,
s1.Order_Date,
s1.Product,
s1.Sales,
s1.Profit
From Sales_data s1
Where s1.Profit > (
	Select Avg(s2.Profit)
    From Sales_data s2
    Where s2.Product = s1.Product
    )
Order By s1.Product, s1.Profit DESC;

