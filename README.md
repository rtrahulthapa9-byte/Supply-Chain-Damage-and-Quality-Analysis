## Supply Chain Damage and Quality Analysis
Analyzed 10,000 purchase orders using SQL to identify losses from damaged goods, short deliveries, and quality failures across carriers, shipping modes, warehouses, suppliers, products, and categories, and built an interactive Power BI dashboard to visualize the findings.
The goal was to practice the full analyst workflow: understand a business problem, ask the right questions, write SQL to answer them

## Business Question and SQL Insights 

#### Which carrier causes the most damage?
Delhivery recorded the highest damaged units (8,136), followed by VRL Logistics and Blue Dart Surface.

#### Which shipping mode causes the most damage?
Road transport had the highest damage (about 29,089 units). Air Freight had the lowest damage, but at a higher shipping cost, so there is a cost trade-off.

#### Which warehouse receives the most defective goods?
Mumbai Central DC handled the highest volume and also had the most defective units. This raises the question of whether it is a volume effect or a handling issue.

#### Do suppliers deliver the full quantity ordered?
Ludhiana Hosiery Works delivered 98.65% of the ordered quantity (59,691 of 60,510 units), a shortfall of 819 units.

#### Which products lose the most to damage?
Hydraulic Pump had the highest damage loss, followed by Running Shoes and Cordless Drill.
#### Which categories are most affected?
Industrial products had the highest damage loss, followed by Electronics and Automotive.

#### How widespread is the quality problem?
37 of 40 products (92.5%) failed the quality check.

After finding these insights in SQL, I built an interactive dashboard in Power BI to present them visually and let users explore the data themselves.
