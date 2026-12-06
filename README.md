# Supply Chain Quality Analysis

![SQL](https://img.shields.io/badge/SQL-Analysis-blue)
![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-yellow)

![Power BI Dashboard](https://github.com/rtrahulthapa9-byte/Supply-Chain-Damage-and-Quality-Analysis/blob/ff3fa6884f25ca752f746af1c72760c98ff7294a/Dataset/Dasboard.png)

## 📌 Project Overview

This project was developed using **Power BI** and **SQL** to analyze supply chain data, focusing on product defects, quality issues, and on-time delivery performance. The analysis covered carrier and shipping mode performance based on On Time and Late deliveries, the amount spent on products, product quality (Pass and Fail), and defective products received.


## 🎯 Project Objective

The main goal of this project is to analyze supply chain defects, product quality, and delivery performance to identify which products, suppliers, routes, and time periods are most affected by defects, quality issues, and delivery delays. The analysis focuses on carrier and shipping mode performance (On Time vs Late deliveries), the amount spent on products, product quality (Pass vs Fail), and defective products received.



## 🔄 Project Workflow

1. Used **SQL** to answer key business questions related to product defects, quality issues, and delivery performance.
2. Wrote SQL queries to extract, clean, join, and aggregate the data to identify problem areas across suppliers, products, routes, and time periods. This included analyzing carrier and shipping mode performance (On Time vs Late deliveries), the amount spent on products, product quality (Pass vs Fail), and defective products received.
3. Exported the analyzed data for the dashboard.
4. Loaded the data into **Power BI**, where I performed data modeling, created DAX measures, and built interactive dashboards to visualize the insights and support better business decisions.



## 🗂️ Dataset

The dataset contains **10,000 purchase orders** covering the period from **January 2024 to December 2025**. It is organized into four tables:

| Table | Description |
|---|---|
| Transaction | Purchase order records |
| Suppliers | 20 suppliers |
| Products | 40 products across 10 categories |
| Warehouses | 10 warehouse locations across 4 regions |



## ❓ Top 5 Business Questions

These 5 key business questions were framed to cover the maximum scope of analysis and uncover meaningful insights from the supply chain data.

1. Which shipping modes contribute the most to late deliveries and on-time deliveries?
2. Which carriers handle the most on-time orders, and which contribute the most to late orders?
3. On which products is the highest and lowest amount spent?
4. Which products have the highest and lowest number of defective units received?
5. Which products have the highest quality pass and quality fail, and what is the overall pass rate?



## 💡 Insights

- Road and Sea Freight together account for about **77%** of all late deliveries (Road alone 48.88%).
- Road and Sea Freight together deliver about **75%** of all on-time orders (Road 51.07%, Sea Freight 24.30%).
- Delhivery, VRL Logistics, BlueDart Surface, and TCI Express together handle about **51%** of all on-time orders (13.42%, 12.79%, 12.63%, 12.22%).
- TCI Express, Delhivery, VRL Logistics, and BlueDart Surface (all road carriers) together account for about **49%** of all late orders.
- The highest amount was spent on **Hydraulic Pump**, and the lowest on **Paracetamol**.
- **Paracetamol** had the highest number of defective products (3,678 units), while **Hydraulic Pump** had the lowest.
- **Engine Oil 1L** ranked highest in quality pass, while **Hydraulic Pump** ranked highest in quality fail.
- Only **94.1%** of products passed the quality check.

## ✅ Recommendations

- Road carriers (TCI Express, Delhivery, VRL Logistics, BlueDart Surface) deliver a very large number of orders, but they also cause the most late orders (about 49%).
- Work closely with suppliers of Paracetamol to reduce the high number of defective units received.
- Check whether the high spending on Hydraulic Pump is justified, as it also has the highest quality failures.
- Strengthen quality checks to raise the 94.1% pass rate.
- Continue monitoring delivery, quality, and spending trends to reduce future financial losses.



## 🛠️ Tools Used

- **SQL** – data extraction, cleaning, joins, and aggregation
- **Power BI** – data modeling, DAX measures, and interactive dashboards


## 🎓 Purpose of the Project

- Practise writing SQL on a realistic, multi-table business dataset.
- Learn how supply chain metrics (damage, fill rate, quality) are defined and analysed.
- Practise turning query output into business insights.
- Build an interactive Power BI dashboard that presents the findings visually.
