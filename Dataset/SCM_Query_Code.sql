
CREATE TABLE FactTable (
    order_id               VARCHAR(20) PRIMARY KEY,
    order_date             DATE NOT NULL,
    supplier_id            VARCHAR(20),
    supplier_country       VARCHAR(60),
    product_id             VARCHAR(20),
    category               VARCHAR(60),
    warehouse_id           VARCHAR(20),
    warehouse_city         VARCHAR(60),
    warehouse_capacity     INTEGER CHECK (warehouse_capacity >= 0),
    region                 VARCHAR(40),
    priority               VARCHAR(20),
    quantity_ordered       INTEGER CHECK (quantity_ordered >= 0),
    quantity_received      INTEGER CHECK (quantity_received >= 0),
    defective_units        INTEGER CHECK (defective_units >= 0),
    unit_cost_inr          NUMERIC(12,2),
    loss_amount            NUMERIC(14,2),
    shipping_mode          VARCHAR(30),
    carrier                VARCHAR(60),
    shipping_cost_inr      NUMERIC(12,2),
    expected_delivery_date DATE,
    actual_delivery_date   DATE,
    order_status           VARCHAR(30),
    quality_check          VARCHAR(30),
    payment_terms          VARCHAR(30),
    payment_status         VARCHAR(30),
    total_spend            NUMERIC(14,2),
    delivery_status_check  VARCHAR(30)
);

CREATE TABLE products (
    product_id           VARCHAR(20) PRIMARY KEY,
    product_name         VARCHAR(150) NOT NULL,
    category             VARCHAR(60),
    supplier_id          VARCHAR(20),
    std_unit_cost_inr    NUMERIC(12,2) CHECK (std_unit_cost_inr >= 0),
    reorder_level_units  INTEGER CHECK (reorder_level_units >= 0),
    unit_weight_kg       NUMERIC(10,3) CHECK (unit_weight_kg >= 0)
);


CREATE TABLE suppliers (
    supplier_id          VARCHAR(20) PRIMARY KEY,
    supplier_name        VARCHAR(150) NOT NULL,
    country              VARCHAR(60),
    supplier_type        VARCHAR(60),
    rating               NUMERIC(2,1) CHECK (rating BETWEEN 1 AND 5),
    std_lead_time_days   SMALLINT CHECK (std_lead_time_days >= 0),
    payment_terms        VARCHAR(30)
);


CREATE TABLE warehouses (
    warehouse_id     VARCHAR(20) PRIMARY KEY,
    warehouse_name   VARCHAR(150) NOT NULL,
    city             VARCHAR(60),
    state            VARCHAR(60),
    region           VARCHAR(40),
    capacity_units   INTEGER CHECK (capacity_units >= 0)
);


ALTER TABLE FactTable RENAME TO Transactions; ---Change Table Name
TRUNCATE TABLE Products; ---Delete all and only rows of table

SELECT * FROM Transactions;
SELECT * FROM Products;
SELECT * FROM Suppliers;
SELECT * FROM Warehouses;


---EXTRACTING VISUALIZATION
SELECT 
   Order_id,
  Order_date,
  Supplier_id,
  Product_id,
  Warehouse_id,
  quantity_received,
  Defective_units,
  Loss_Amount,
  Shipping_Mode,
  Carrier,
  Quality_Check,
  Total_Spend,
  Delivery_Status_Check
FROM Transactions


SELECT 
    product_id,          
    product_name,    
    category
FROM Products


SELECT
     supplier_id,        
     supplier_name,      
     country 
FROM Suppliers


SELECT
     warehouse_id,        
     warehouse_name,      
     region 
FROM Warehouses

--------------------------New Analysis------------------------------------------------

SELECT * FROM Transactions;
SELECT * FROM Suppliers

/* 

1.Road and Sea Freight together account for about 77% of all late deliveries (Road alone 48.88%)
2.Road and Sea Freight together deliver about 75% of all on-time orders (Road 51.07%, Sea Freight 24.30%)
3.Delhivery, VRL Logistics, BlueDart Surface and TCI Express together handle about 51% 
  of all on-time orders (13.42%, 12.79%, 12.63%, 12.22%)
4.TCI Express, Delhivery, VRL Logistics and BlueDart Surface (all road carriers) together account for about 49% of all late orders
5.The highest amount was spent on Hydraulic Pump, and the lowest on Paracetamol.
6.Paracetamol had the highest number of defective products (3,678 units), while Hydraulic Pump had the lowest.
7.Engine Oil 1L ranked highest in quality pass, while Hydraulic Pump ranked highest in quality fail.
8.Only 94.1% of products passed the quality check.

*/



--SHIPPING MODE

1.SELECT 
    Shipping_mode AS Transport_Mode,
    COUNT(Order_id) AS TotalOrder,
    ROUND(
        COUNT(Order_id) * 100.0 / SUM(COUNT(Order_id)) OVER (),
    2) AS Late_Pct
FROM Transactions
WHERE Delivery_Status_Check = 'Late'
GROUP BY Shipping_mode
ORDER BY Late_Pct DESC;



2.SELECT 
    Shipping_mode AS Transport_Mode,
    COUNT(Order_id) AS TotalOrder,
    ROUND(
        COUNT(Order_id) * 100.0 / SUM(COUNT(Order_id)) OVER (),
    2) AS OnTime_Pct
FROM Transactions
WHERE Delivery_Status_Check IN ('On Time','Early')
GROUP BY Shipping_mode
ORDER BY OnTime_Pct DESC;


    

--CARRIER

3. SELECT 
    Carrier,
    COUNT(Order_id) AS TotalOrder,
    ROUND(
        COUNT(Order_id) * 100.0 / SUM(COUNT(Order_id)) OVER (),
    2) AS OnTime_Pct
FROM Transactions
WHERE Delivery_Status_Check IN ('On Time','Early')
GROUP BY Carrier
ORDER BY OnTime_Pct DESC;


4. SELECT 
    Carrier,
    COUNT(Order_id) AS TotalOrder,
    ROUND(
        COUNT(Order_id) * 100.0 / SUM(COUNT(Order_id)) OVER (),
    2) AS Late_Pct
FROM Transactions
WHERE Delivery_Status_Check IN ('Late')
GROUP BY Carrier
ORDER BY Late_Pct DESC;







--PRODUCTS

SELECT  -- Spend 
     p.product_name,
	SUM(t.Total_spend) AS  Total_Spend 
FROM Transactions t
LEFT JOIN Products p
ON p.Product_id=t.Product_id
GROUP BY  p.product_name
ORDER BY Total_Spend  DESC
LIMIT 10




SELECT -- Defective
     p.product_name,
	SUM(t.Defective_units) AS  Total_Defective
FROM Transactions t
LEFT JOIN Products p
ON p.Product_id=t.Product_id
GROUP BY  p.product_name
ORDER BY Total_Defective DESC
LIMIT 10



SELECT  --FAIL VS PASS
      p.product_name,
      COUNT(t.Order_id) FILTER (WHERE Quality_Check ='Pass') AS Total_Pass,
	  COUNT(t.Order_id) FILTER (WHERE Quality_Check ='Fail') AS Total_Fail  
FROM Transactions t
LEFT JOIN Products p
ON p.Product_id=t.Product_id
GROUP BY  p.product_name
ORDER BY  Total_Fail   DESC



SELECT 
    ROUND(
        COUNT(t.Order_id) FILTER (WHERE t.Quality_Check = 'Pass') * 100.0 
        / COUNT(t.Order_id), 
    2) AS Quality_Pass_Pct
FROM Transactions t;












------------------------------------------------------------------------------------------------------------------------
/* Which product categories and products have the highest defective units, defect rate, and loss amount?
  (Covers damage by product, cost impact,and the loss as a % of spend)
  */

---Product Category
SELECT
    Category AS ProductCategory,
    SUM(Defective_Units) AS DamageProduct,
    ROUND(
        SUM(Defective_Units) * 100.0 / NULLIF(SUM(Quantity_received), 0),
        2
    ) AS DefectRatePct,
	ROUND(
	      SUM(Loss_Amount)*100.0 / NULLIF(SUM(Total_Spend),0),2 
		  ) AS LossPct
FROM Transactions
GROUP BY Category
ORDER BY DefectRatePct DESC;



---Product Name
SELECT
    p.Product_Name AS ProductName,
    SUM(t.Defective_Units) AS DamageProduct,
    ROUND(
        SUM(t.Defective_Units) * 100.0 / NULLIF(SUM(t.Quantity_received), 0),
        2
    ) AS DefectRatePct,
	ROUND(
	      SUM(t.Loss_Amount)*100.0 / NULLIF(SUM(t.Total_Spend),0),2 
		  ) AS LossPct
FROM Transactions t
JOIN Products p
ON t.Product_id=p.Product_id
GROUP BY p.Product_Name
ORDER BY LossPct DESC
LIMIT 1
























-----------------------------------------------------------------------------------------------

/*Which suppliers and supplier countries have the highest quality check fail rate and the most defective units?
(Covers supplier performance, quality analysis, and short shipments)*/



SELECT 
     s.Country,
	 SUM(t.Defective_Units) AS TotalDamage,
	 COUNT(*) FILTER ( WHERE t.Quality_Check='Fail') AS TotalQualityFails
FROM Suppliers s
FULL JOIN Transactions t
ON t.Supplier_id=s.Supplier_id
GROUP BY Country
ORDER BY TotalDamage DESC

/*India accounts for about 76% of all damaged units (37,090) and 355 quality fails, driven mainly by its supplier volume. China (3,355) and 
Thailand (2,314) follow. Germany has the fewest quality fails (9). UAE has no transactions*/

SELECT 
     s.Supplier_Name,
	 SUM(t.Defective_Units) AS TotalDamage,
	 COUNT(*) FILTER ( WHERE t.Quality_Check='Fail') AS TotalQualityFails
FROM Suppliers s
FULL JOIN Transactions t
ON t.Supplier_id=s.Supplier_id
GROUP BY s.Supplier_Name
ORDER BY TotalDamage DESC
LIMIT 1

/*Mumbai Pharma Labs has the highest damage (6,923 units), followed by Gujarat Packaging Industries (3,982).
Vietnam Footwear Co has the most quality fails (49), while Hamburg Industrial Supplies has the fewest (9). Dubai Trading FZE has no transactions*/




-----------------------------------------------------------------------------------------

/* Which warehouses and regions receive the most damaged and  failed-quality goods?
(Covers location-based analysis, i.e. "where") */

SELECT 
     w.Warehouse_Name,
	 SUM(t.Defective_Units) AS TotalDamage,
	 COUNT(*) FILTER ( WHERE t.Quality_Check='Fail') AS TotalQualityFails
FROM Warehouses w
LEFT JOIN Transactions t
ON t.Warehouse_id=w.Warehouse_id
GROUP BY w.Warehouse_Name
ORDER BY TotalDamage DESC

/*
Mumbai Central DC recive the highest damage (7,035 units) and the most quality fails (90), followed by Kolkata Hub (6,390 / 75) and Delhi NCR DC (5,997 / 71). 
Guwahati DC is the cleanest (1,967 / 16).
*/



SELECT 
     w.Region,
	 SUM(t.Defective_Units) AS TotalDamage,
	 COUNT(*) FILTER ( WHERE t.Quality_Check='Fail') AS TotalQualityFails
FROM Warehouses w
LEFT JOIN Transactions t
ON t.Warehouse_id=w.Warehouse_id
GROUP BY w.Region
ORDER BY TotalDamage DESC

/*West receive the highest damage (15,741 units) and quality fails (206), followed by South (13,605 / 165) and North (11,465 / 137). 
East is the best region (8,357 / 91)*/






----------------------------------------------------------------------------------------------

/* Which shipping modes and carriers have the highest defect rate, return rate, and late deliveries?
(Covers logistics, route risk, and the link between delays and damage) */


SELECT 
    Shipping_Mode,
	--SUM(Defective_Units) AS TotalDamage,
	ROUND(
        SUM(Defective_Units) * 100.0 / NULLIF(SUM(Quantity_received), 0),
        2
    ) AS DefectRatePct,
	COUNT(*) FILTER( WHERE Delivery_Status_Check IN ('On Time','Early')) AS On_Time_Delivery
FROM Transactions
GROUP BY Shipping_Mode

/*Defect rates are similar across shipping modes (1.93% to 2.17%). Sea Freight has the highest rate (2.17%) and Rail the lowest (1.93%). 
Road records the most damaged units mainly because it carries the highest volume.*/



SELECT 
    Carrier,
	--SUM(Defective_Units) AS TotalDamage,
	ROUND(
        SUM(Defective_Units) * 100.0 / NULLIF(SUM(Quantity_received), 0),
        2
    ) AS DefectRatePct,
	COUNT(*) FILTER( WHERE Delivery_Status_Check IN ('On Time','Early')) AS On_Time_Delivery
FROM Transactions
GROUP BY Carrier

/*MSC (2.34%), Delhivery (2.23%) and Maersk Line (2.20%) have the highest defect rates, while TCI Express (1.85%) has the lowest. 
Delhivery combines the highest on-time volume with an above-average defect rate.*/



----------------------------------------------------------------------------------------------------------




/*How do defects, quality failures, and loss amount change month by month and year by year (2024 vs 2025)?
  (Covers trends, seasonal peaks, and "when") */

SELECT * FROM Transactions


/* SELECT
    EXTRACT(YEAR FROM order_date)  AS Year,
    EXTRACT(MONTH FROM order_date) AS Month,
    SUM(Defective_Units) AS TotalDefects,
    COUNT(*) FILTER (WHERE Quality_Check = 'Fail') AS QualityFails,
    SUM(Loss_Amount) AS TotalLoss
FROM Transactions
WHERE EXTRACT(YEAR FROM order_date) IN (2024, 2025)
GROUP BY EXTRACT(YEAR FROM order_Date), EXTRACT(MONTH FROM Order_date)
ORDER BY Year, Month;*/


SELECT
     EXTRACT(YEAR FROM order_date)  AS Years,
     SUM(Defective_Units) AS TotalDefects,
     COUNT(*) FILTER (WHERE Quality_Check = 'Fail') AS QualityFails,
     SUM(Loss_Amount) AS TotalLoss
FROM Transactions
GROUP BY  Years




SELECT 
     EXTRACT(MONTH FROM order_date) AS Months,
	 SUM(Defective_Units) AS TotalDefects,
     COUNT(*) FILTER (WHERE Quality_Check = 'Fail') AS QualityFails,
     SUM(Loss_Amount) AS TotalLoss
FROM Transactions
GROUP BY  Months
ORDER BY Months ASC
/* Losses peak in Oct-Dec (Q4), with November the worst month (4,855 defective units, 73 quality fails, loss of 1,478,658.00)*/






----THE END 














---------------------------------------------------------------------------
SELECT 
    Carrier,
    SUM(Total_Spend) AS TotalCost_Million,
    SUM(Defective_Units) AS TotalDefectiveUnits
FROM Transactions
GROUP BY Carrier
ORDER BY TotalDefectiveUnits DESC
LIMIT 3

/* Delhivery has the highest damage (8,136 units, with a loss of 68,887,080.38),
followed by VRL Logistics and Blue Dart Surface.*/
-----------------------------------------------------------------------------------------------------

SELECT 
     w.Warehouse_Name,
     SUM(t.quantity_received ) AS Filled,
	 SUM(t.Defective_Units)  AS Defective_Units,
	 SUM(t.Loss_Amount) AS Total_Loss
FROM Transactions t
JOIN Warehouses w
ON w.Warehouse_id=t.Warehouse_id
GROUP BY   w.Warehouse_Name
ORDER BY Defective_Units DESC

/* Mumbai Central DC handled the highest volume of received units, 
and it also had the most defective units, resulting in a loss of 1,741,963.70. */


---------------------------------------------------------------------------------
SELECT
      p.Product_Name,
	  COUNT(*) FILTER ( WHERE Quality_Check = 'Fail') AS Quality_Fails,
	  COUNT(*) FILTER ( WHERE Quality_Check = 'Pass') AS Quality_Pass
FROM Transactions t
FULL JOIN Products p
ON t.Product_id=p.Product_id
GROUP BY  p.Product_Name
ORDER BY  Quality_Fails DESC

/* 
37 of 40 products (92.5%) failed the quality check
*/

-----------------------------------------------------------------------------------------------------------
SELECT
     Shipping_Mode,
	 SUM(Shipping_Cost_Inr) AS TotalsCost,
	 SUM(Defective_Units) AS TotalsDefectiveUnits
FROM Transactions
GROUP BY Shipping_Mode
ORDER BY TotalsCost DESC

/* Road transport accounts for the highest product damage (about 29,089 units, with a loss of 8,120,932.70).
Air Freight has the lowest damage, but at a higher shipping cost
*/


-------------------------------------------------------------------------------------------------------------
SELECT
    s.Supplier_Name,
    SUM(t.Quantity_ordered)  AS Total_Ordered,
    SUM(t.Quantity_received) AS Total_Received,
    ROUND(
        SUM(t.Quantity_received) * 100.0 / NULLIF(SUM(t.Quantity_ordered), 0),
        2
    ) AS Received_Percentage
FROM Suppliers s
LEFT JOIN Transactions t
    ON t.Supplier_id = s.Supplier_id
GROUP BY s.Supplier_Name
ORDER BY Received_Percentage ASC;

/* 
Ludhiana Hosiery Works delivered only 98.65% of the ordered quantity (received 59691 out of 60510 units), a shortfall of 819 units.
*/


----------------------------------------------------------------------------------------------------------
SELECT
      p.Product_Name,
	  SUM(t.Loss_Amount) AS Loss_Amount,
	  SUM(t.Defective_Units) AS Total_Damage
FROM Transactions t
FULL JOIN Products p
ON t.Product_id=p.Product_id
GROUP BY  p.Product_Name
ORDER BY  Loss_Amount DESC
LIMIT 3

/* Hydraulic Pump recorded the highest losses due to damage, totaling 1,661,201.81 across 172 damaged units.
Running Shoes and Cordless Drill ranked second and third, respectively 
*/

-----------------------------------------------------------------------------------------------------------------
SELECT
      p.Category,
	  SUM(t.Loss_Amount) AS Loss_Amount,
	  SUM(t.Defective_Units) AS Total_Damage
FROM Transactions t
FULL JOIN Products p
ON t.Product_id=p.Product_id
GROUP BY  p.Category
ORDER BY  Loss_Amount DESC
LIMIT 3

/* Industrial products recorded the highest losses due to damage, totaling 3,107,683.59 across 3,913 damaged units.
Electronics and Automotive ranked second and third, respectively. */

-----------------------------------------------------------------------------------------------------------------------












--- TOP 5 PRODUCTS WITH HIGHEST DEFECTIVE UNITS--

SELECT-----VARIANT 1
     p.Product_Name ,
	 SUM(t.Defective_Units) AS Total_Defective_Units
FROM Transactions t
JOIN Products p
ON t.Product_ID=p.Product_ID
GROUP BY p.Product_ID,p.Product_Name 
ORDER BY Total_Defective_Units DESC
LIMIT 5;

SELECT---VARIANT 2
    p.Product_Name,
    t.Shipping_Mode,
    SUM(t.Defective_Units) AS Total_Defective_Units
FROM Transactions t
JOIN Products p
    ON t.Product_ID = p.Product_ID
WHERE t.Product_ID = (
    SELECT Product_ID
    FROM Transactions
    GROUP BY Product_ID
    ORDER BY SUM(Defective_Units) DESC
    LIMIT 1
)
GROUP BY p.Product_Name, t.Shipping_Mode
ORDER BY Total_Defective_Units DESC;






---Carrier vs Total Spend  vs Defectiveunits

SELECT  ----Variation 1
     Carrier,
	 SUM(Total_Spend) AS TotalsCost,
	 SUM(Defective_Units) AS TotalsDefectiveUnits
FROM Transactions
GROUP BY Carrier
ORDER BY TotalsDefectiveUnits DESC

SELECT  ----Variantion 2 
    Carrier,
    TO_CHAR(SUM(Total_Spend), 'FM99,99,99,99,999') AS TotalCost,  ---Converting into comma
    TO_CHAR(SUM(Defective_Units), 'FM99,99,99,999') AS TotalDefectiveUnits ---Converting into comma
FROM Transactions
GROUP BY Carrier
ORDER BY SUM(Defective_Units) DESC;




---Supplier vs Defective units vs Loss Amount

SELECT
     s.Supplier_Name,
	 SUM(t.Defective_Units) AS Total_Defective,
	 SUM(t.Loss_Amount) AS Total_Loss
FROM Transactions t
JOIN Suppliers s
ON t.Supplier_ID=s.Supplier_ID	 
GROUP BY  s.Supplier_Name
ORDER BY Total_Loss DESC


---QUALITY CHECK OF PRODUCTS

SELECT  ---VARIATION 1
    P.Product_Name,
    COUNT(*) FILTER (WHERE T.Quality_Check = 'Pass') AS Pass,
    COUNT(*) FILTER (WHERE T.Quality_Check = 'Fail') AS Fail
FROM Transactions T
JOIN Products P
    ON T.Product_ID = P.Product_ID
GROUP BY P.Product_Name
ORDER BY Fail DESC;


SELECT  ---VARIANTION 2
    P.Product_Name,
     SUM(t.Defective_Units) AS Total_Defective,
    COUNT(*) FILTER (WHERE T.Quality_Check = 'Fail') AS Fail
FROM Transactions T
JOIN Products P
    ON T.Product_ID = P.Product_ID
GROUP BY P.Product_Name
ORDER BY Total_Defective DESC;



















