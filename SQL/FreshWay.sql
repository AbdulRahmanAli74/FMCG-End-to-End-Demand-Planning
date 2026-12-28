USE FreshWay_DemandPlanning;
GO

-- Products Investigation
-- 1- Check Product Distribution across categories
SELECT Category, COUNT(*) AS products_count
FROM stg.Products
GROUP BY Category;
-- 2- Check Product Status ( Active, Discontinued and Phase-out)
SELECT Product_Status, COUNT(*) AS products_count
FROM stg.Products
GROUP BY Product_Status;
-- 3- Deep investigate into Phase out products.
SELECT Product_Name, Category, Discontinued_Date
FROM stg.Products
WHERE Product_Status = 'Phase-Out'
ORDER BY Discontinued_Date;
-- 4- Check Available stock for each product
SELECT p.Product_Name, p.Discontinued_Date,
       SUM(i.Available_Stock) AS available_stock
FROM stg.Products p
JOIN stg.Inventory_Snapshots i ON i.Product_ID = p.Product_ID
WHERE p.Product_Status = 'Phase-Out'
  AND i.Snapshot_Date = (SELECT MAX(Snapshot_Date) FROM stg.Inventory_Snapshots)
GROUP BY p.Product_Name, p.Discontinued_Date
ORDER BY p.Discontinued_Date;
-- 5- Compare Sales forecast with abvailable stock
WITH stock AS (
    SELECT Product_ID, SUM(Available_Stock) AS available_stock
    FROM stg.Inventory_Snapshots
    WHERE Snapshot_Date = (SELECT MAX(Snapshot_Date) FROM stg.Inventory_Snapshots)
    GROUP BY Product_ID
),
forecast AS (
    SELECT Product_ID, SUM(Forecast_Qty) AS forecast_qty
    FROM stg.Sales_Forecast
    WHERE Forecast_Month >= '2027-01-01'
    GROUP BY Product_ID
)
SELECT p.Product_Name, p.Discontinued_Date,
       s.available_stock, f.forecast_qty,
       f.forecast_qty - s.available_stock AS gap
FROM stg.Products p
JOIN stock s    ON s.Product_ID = p.Product_ID
JOIN forecast f ON f.Product_ID = p.Product_ID
WHERE p.Product_Status = 'Phase-Out'
ORDER BY p.Discontinued_Date;

-- Show the last 6 months Average demand for each phase-out prodcut  ==> finding #1
SELECT p.Product_Name,
       SUM(d.Recommended_Baseline_Demand) / 6.0 AS avg_actual_per_month
FROM stg.Demand_History_Monthly d
JOIN stg.Products p ON p.Product_ID = d.Product_ID
WHERE p.Product_Status = 'Phase-Out'
  AND d.Demand_Month >= '2026-07-01'
GROUP BY p.Product_Name;
-- Check if season and occasion like (Ramadan Month will affect the demand ) evidance for Finding #1
SELECT YEAR(d.Demand_Month) AS demand_year,
       SUM(d.Recommended_Baseline_Demand) / 3.0 AS avg_per_month_Infirst3
FROM stg.Demand_History_Monthly d
JOIN stg.Products p ON p.Product_ID = d.Product_ID
WHERE p.Product_Name = 'Nile Harvest Black Tea 200g'
  AND MONTH(d.Demand_Month) IN (1, 2, 3)
GROUP BY YEAR(d.Demand_Month)
ORDER BY demand_year;

-- Compare forecast and actual demand on category, can be go further on channel and even on product ==> finding 2 Go deep with HouseHold Category 
SELECT p.Category,
       SUM(f.Forecast_Qty) AS forecast_qty,
       SUM(d.Recommended_Baseline_Demand) AS actual_qty,
       100.0 * (SUM(f.Forecast_Qty) - SUM(d.Recommended_Baseline_Demand))
             / SUM(d.Recommended_Baseline_Demand) AS bias_pct
FROM stg.Sales_Forecast f
JOIN stg.Demand_History_Monthly d
  ON  d.Product_ID    = f.Product_ID
  AND d.Sales_Channel = f.Sales_Channel
  AND d.Demand_Month  = f.Forecast_Month
JOIN stg.Products p ON p.Product_ID = f.Product_ID
WHERE YEAR(f.Forecast_Month) = 2026
  AND d.Is_Full_Active_Month = 1
GROUP BY p.Category
ORDER BY bias_pct DESC;

-- Go deep with HouseHold Category as it brings high bias which mean high cash tied up and even an obsolosence 
SELECT TOP 10
       f.Sales_Channel,
       p.Product_Name,
       SUM(f.Forecast_Qty) AS forecast_qty,
       SUM(d.Recommended_Baseline_Demand) AS actual_qty,
       SUM(f.Forecast_Qty) - SUM(d.Recommended_Baseline_Demand) AS extra_cases
FROM stg.Sales_Forecast f
JOIN stg.Demand_History_Monthly d
  ON  d.Product_ID    = f.Product_ID
  AND d.Sales_Channel = f.Sales_Channel
  AND d.Demand_Month  = f.Forecast_Month
JOIN stg.Products p ON p.Product_ID = f.Product_ID
WHERE YEAR(f.Forecast_Month) = 2026
  AND d.Is_Full_Active_Month = 1
  AND p.Category = 'Household Cleaning'
GROUP BY f.Sales_Channel, p.Product_Name
ORDER BY extra_cases DESC;

-- Go deep with CleanNile as it has more than 2.5 times of its actual demand as a forecasted
SELECT f.Sales_Channel,
       SUM(f.Forecast_Qty) AS forecast_qty,
       SUM(d.Recommended_Baseline_Demand) AS actual_qty,
       1.0 * SUM(f.Forecast_Qty)
           / NULLIF(SUM(d.Recommended_Baseline_Demand), 0) AS ratio
FROM stg.Sales_Forecast f
JOIN stg.Demand_History_Monthly d
  ON  d.Product_ID    = f.Product_ID
  AND d.Sales_Channel = f.Sales_Channel
  AND d.Demand_Month  = f.Forecast_Month
JOIN stg.Products p ON p.Product_ID = f.Product_ID
WHERE p.Product_Name = 'CleanNile Detergent Powder 2.5kg'
  AND YEAR(f.Forecast_Month) = 2026
GROUP BY f.Sales_Channel;

-- check is this a habit, or just one or two bad months?
SELECT f.Forecast_Month,
       f.Forecast_Qty,
       d.Recommended_Baseline_Demand AS actual_qty,
       f.Forecast_Qty - d.Recommended_Baseline_Demand AS extra_cases
FROM stg.Sales_Forecast f
JOIN stg.Demand_History_Monthly d
  ON  d.Product_ID    = f.Product_ID
  AND d.Sales_Channel = f.Sales_Channel
  AND d.Demand_Month  = f.Forecast_Month
JOIN stg.Products p ON p.Product_ID = f.Product_ID
WHERE p.Product_Name  = 'CleanNile Detergent Powder 2.5kg'
  AND f.Sales_Channel = 'Wholesalers'
  AND YEAR(f.Forecast_Month) = 2026
ORDER BY f.Forecast_Month;

-- Check if this usually positive bias lead to the stock going up and tie up more cash
SELECT i.Snapshot_Date,
       SUM(i.Closing_Stock) AS stock
FROM stg.Inventory_Snapshots i
JOIN stg.Products p ON p.Product_ID = i.Product_ID
WHERE p.Product_Name = 'CleanNile Detergent Powder 2.5kg'
  AND YEAR(i.Snapshot_Date) = 2026
GROUP BY i.Snapshot_Date
ORDER BY i.Snapshot_Date;
-- Month cover
WITH weekly_stock AS (
    SELECT i.Snapshot_Date, SUM(i.Closing_Stock) AS total_stock
    FROM stg.Inventory_Snapshots i
    JOIN stg.Products p ON p.Product_ID = i.Product_ID
    WHERE p.Product_Name = 'CleanNile Detergent Powder 2.5kg'
      AND YEAR(i.Snapshot_Date) = 2026
    GROUP BY i.Snapshot_Date
)
SELECT AVG( total_stock) AS avg_stock
FROM weekly_stock;

-- Go through stockout Items
SELECT TOP 10
       p.Product_Name,
       p.Category,
       SUM(l.Supply_Shortage_Cancelled_Qty) AS shortage_cases,
       SUM(l.Ordered_Qty) AS ordered_cases,
       100.0 * SUM(l.Supply_Shortage_Cancelled_Qty) / SUM(l.Ordered_Qty) AS lost_pct
FROM stg.Sales_Order_Lines l
JOIN stg.Sales_Order_Header h ON h.Order_ID = l.Order_ID
JOIN stg.Products p ON p.Product_ID = l.Product_ID
WHERE YEAR(h.Order_Date) = 2026
GROUP BY p.Product_Name, p.Category
ORDER BY shortage_cases DESC;

-- Investigate the highest product of shortage, That happen but when ? ==> that happen in Jan and Nov and this is because jump in demand but why this jump happen ?
SELECT MONTH(h.Order_Date) AS order_month,
       SUM(l.Ordered_Qty) AS ordered_cases,
       SUM(l.Supply_Shortage_Cancelled_Qty) AS shortage_cases
FROM stg.Sales_Order_Lines l
JOIN stg.Sales_Order_Header h ON h.Order_ID = l.Order_ID
JOIN stg.Products p ON p.Product_ID = l.Product_ID
WHERE p.Product_Name = 'Baladi Farms Drinking Yoghurt 500g'
  AND YEAR(h.Order_Date) = 2026
GROUP BY MONTH(h.Order_Date)
ORDER BY order_month; 

-- Check if ther is a promotion or another affect 
SELECT pr.Promotion_Type, pr.Start_Date, pr.End_Date,
       pr.Discount_Percentage, pr.Promotion_Channel
FROM stg.Promotions pr
JOIN stg.Products p ON p.Product_ID = pr.Product_ID
WHERE p.Product_Name = 'Baladi Farms Drinking Yoghurt 500g'
ORDER BY pr.Start_Date; -- No promotion, is there any change in price ?

-- Price Checking 
SELECT ph.Effective_From, ph.Effective_To, ph.Unit_Price
FROM stg.Product_Price_History ph
JOIN stg.Products p ON p.Product_ID = ph.Product_ID
WHERE p.Product_Name = 'Baladi Farms Drinking Yoghurt 500g'
ORDER BY ph.Effective_From; -- No Change in price


-- Check Orderd profile 
SELECT h.Order_Date, c.Customer_Name, h.Sales_Channel,
       l.Ordered_Qty, l.Supply_Shortage_Cancelled_Qty AS shortage_qty
FROM stg.Sales_Order_Lines l
JOIN stg.Sales_Order_Header h ON h.Order_ID = l.Order_ID
JOIN stg.Customers c ON c.Customer_ID = h.Customer_ID
JOIN stg.Products p ON p.Product_ID = l.Product_ID
WHERE p.Product_Name = 'Baladi Farms Drinking Yoghurt 500g'
  AND h.Order_Date >= '2026-11-01'
  AND h.Order_Date <  '2026-12-01'
ORDER BY l.Ordered_Qty DESC;


-- Forecast Accuracy 
CREATE OR ALTER VIEW stg.v_Forecast_Accuracy AS
SELECT f.Product_ID,
       f.Sales_Channel,
       f.Forecast_Month,
       f.Forecast_Qty,
       d.Recommended_Baseline_Demand AS Actual_Qty
FROM stg.Sales_Forecast f
JOIN stg.Demand_History_Monthly d
  ON  d.Product_ID    = f.Product_ID
  AND d.Sales_Channel = f.Sales_Channel
  AND d.Demand_Month  = f.Forecast_Month
WHERE d.Is_Full_Active_Month = 1;

-- Ramadan Effect
WITH monthly AS (
    SELECT p.Category, d.Demand_Month,
           SUM(d.Recommended_Baseline_Demand) AS qty
    FROM stg.Demand_History_Monthly d
    JOIN stg.Products p ON p.Product_ID = d.Product_ID
    GROUP BY p.Category, d.Demand_Month
)
SELECT Category,
       1.0 * AVG(CASE WHEN Demand_Month IN ('2024-03-01','2025-02-01','2026-02-01')
                      THEN 1.0 * qty END)
       / AVG(1.0 * qty) AS ramadan_index
FROM monthly
GROUP BY Category
ORDER BY ramadan_index DESC;


-- Compare Ramadan 2027 with previous Ramadan(s)
SELECT YEAR(d.Demand_Month) AS demand_year,
       MONTH(d.Demand_Month) AS month_no,
       SUM(d.Recommended_Baseline_Demand) AS qty
FROM stg.Demand_History_Monthly d
JOIN stg.Products p ON p.Product_ID = d.Product_ID
WHERE p.Category = 'Food & Beverages'
  AND MONTH(d.Demand_Month) <= 4
GROUP BY YEAR(d.Demand_Month), MONTH(d.Demand_Month)
UNION ALL
SELECT 2027, MONTH(Forecast_Month), SUM(final_forecast)
FROM stg.Forecast_2027
WHERE MONTH(Forecast_Month) <= 4
  AND Product_ID IN (SELECT Product_ID FROM stg.Products
                     WHERE Category = 'Food & Beverages')
GROUP BY MONTH(Forecast_Month)
ORDER BY demand_year, month_no;


--ABC
SELECT Product_Name, value, cv
FROM stg.ABC_XYZ
WHERE ABC = 'A' AND XYZ = 'Z';

WITH weekly AS (
    SELECT a.ABC, i.Snapshot_Date,
           SUM(i.Closing_Stock * p.Unit_Cost) AS stock_value
    FROM stg.Inventory_Snapshots i
    JOIN stg.ABC_XYZ a  ON a.Product_ID = i.Product_ID
    JOIN stg.Products p ON p.Product_ID = i.Product_ID
    WHERE YEAR(i.Snapshot_Date) = 2026
    GROUP BY a.ABC, i.Snapshot_Date
),
shortage AS (
    SELECT a.ABC,
           100.0 * SUM(l.Supply_Shortage_Cancelled_Qty) / SUM(l.Ordered_Qty) AS shortage_pct
    FROM stg.Sales_Order_Lines l
    JOIN stg.Sales_Order_Header h ON h.Order_ID = l.Order_ID
    JOIN stg.ABC_XYZ a ON a.Product_ID = l.Product_ID
    WHERE YEAR(h.Order_Date) = 2026
    GROUP BY a.ABC
)
SELECT w.ABC, AVG(w.stock_value) AS avg_actual_stock_value, s.shortage_pct
FROM weekly w
JOIN shortage s ON s.ABC = w.ABC
GROUP BY w.ABC, s.shortage_pct
ORDER BY w.ABC;