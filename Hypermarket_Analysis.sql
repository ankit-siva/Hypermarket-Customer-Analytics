USE hypermart;

-- Q1 --

SELECT
    Gender,
    AVG(Customer_Total_value) AS Avg_Customer_Value
FROM customer
GROUP BY Gender;

-- Q2 --

SELECT
    Customer_ID,
    Total_Orders,
    (SELECT AVG(Total_Orders) FROM customer) AS Overall_Avg_Orders
FROM customer
WHERE Total_Orders > (
    SELECT AVG(Total_Orders)
    FROM customer
);

-- Q3 --

SELECT
    COUNT(*) AS Total_Customers,
    COUNT(CASE
        WHEN Points_redemed > 0 THEN 1
    END) AS Customers_With_Redemptions,
    (COUNT(CASE
        WHEN Points_redemed > 0 THEN 1
    END) * 100.0 / COUNT(*)) AS Percentage
FROM customer;

-- Q4 --

SELECT
    Customer_ID,
    Total_Orders,
    RANK() OVER (
        ORDER BY Total_Orders DESC
    ) AS Order_Rank
FROM customer;

-- Q5 --

SELECT
    Gender,
    Avg_Points_Earned,
    RANK() OVER (
        ORDER BY Avg_Points_Earned DESC
    ) AS Points_Rank
FROM (
    SELECT
        Gender,
        AVG(Points_earned) AS Avg_Points_Earned
    FROM customer
    GROUP BY Gender
) AS gender_points;

-- Q6 --

SELECT
    YEAR(FTD) AS Year,
    MONTH(FTD) AS Month,
    COUNT(*) AS New_Customers,
    LAG(COUNT(*)) OVER (
        ORDER BY YEAR(FTD), MONTH(FTD)
    ) AS Prev_Month_New_Customers,
    COUNT(*) - LAG(COUNT(*)) OVER (
        ORDER BY YEAR(FTD), MONTH(FTD)
    ) AS MoM_Change
FROM customer
WHERE FTD IS NOT NULL
GROUP BY YEAR(FTD), MONTH(FTD)
ORDER BY Year, Month;

-- Q7 --

SELECT
    Merchant_Location,
    Customer_ID,
    Total_Sales,
    Location_Rank
FROM (
    SELECT
        p.Merchant_Location,
        t.USER_ID AS Customer_ID,
        SUM(t.sale_amount) AS Total_Sales,
        RANK() OVER (
            PARTITION BY p.Merchant_Location
            ORDER BY SUM(t.sale_amount) DESC
        ) AS Location_Rank
    FROM transactions AS t
    JOIN product AS p
        ON t.product_id = p.Product_Id
        AND t.merchant_id = p.Merchant_id
    GROUP BY p.Merchant_Location, t.USER_ID
) AS ranked_customers
WHERE Location_Rank = 1;

-- Q8 --

SELECT
    YEAR(FTD) AS Year,
    MONTH(FTD) AS Month,
    COUNT(*) AS New_Customers,
    SUM(COUNT(*)) OVER (
        ORDER BY YEAR(FTD), MONTH(FTD)
    ) AS Running_Total
FROM customer
WHERE FTD IS NOT NULL
GROUP BY YEAR(FTD), MONTH(FTD)
ORDER BY Year, Month;

-- Q9 --

SELECT
    t.USER_ID AS Customer_ID,
    WEEK(t.order_time) AS Week_Number,
    COUNT(*) AS Transactions_Handled
FROM transactions AS t
JOIN customer AS c
    ON t.USER_ID = c.Customer_ID
WHERE c.Total_Orders >= (
    SELECT MIN(Total_Orders)
    FROM (
        SELECT Total_Orders
        FROM customer
        ORDER BY Total_Orders DESC
        LIMIT 5
    ) AS top_five
)
GROUP BY t.USER_ID, WEEK(t.order_time)
ORDER BY Customer_ID, Week_Number;

-- Q10 --

SELECT
    o.Gender,
    o.Avg_Order_Value,
    p.Avg_Points_Earned
FROM (
    SELECT
        c.Gender,
        AVG(t.Order_Value) AS Avg_Order_Value
    FROM customer AS c
    JOIN (
        SELECT
            USER_ID,
            order_id,
            SUM(sale_amount) AS Order_Value
        FROM transactions
        GROUP BY USER_ID, order_id
    ) AS t
        ON c.Customer_ID = t.USER_ID
    GROUP BY c.Gender
) AS o
JOIN (
    SELECT
        Gender,
        AVG(Points_earned) AS Avg_Points_Earned
    FROM customer
    GROUP BY Gender
) AS p
    ON o.Gender = p.Gender;
