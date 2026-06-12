# 📊 Sales Performance Analysis

This project presents a sales performance analysis for an online retail and e-commerce dataset using SQL and Power BI. It shows how to clean, process, analyze, and visualize sales data to find useful business insights and support better decision-making.

## 🧾 Project Overview

The objective of this project is to analyze sales performance by looking at revenue, customer behavior, product performance, category trends, payment methods, city-level sales, and review scores. SQL is used for data cleaning, aggregation, and KPI extraction. Power BI is used to create an interactive dashboard to make the results easier to understand.

## 🛠️ Tools Used

**PostgreSQL / pgAdmin** — For querying, cleaning, aggregation, and KPI extraction  
👉 SQL Code

**Power BI** — For data visualization and dashboarding  
👉 Dashboard Screenshot

**Excel / CSV** — Raw dataset in spreadsheet format  
👉 Dataset File

## 📂 Dataset Description

The dataset contains transactional online retail sales data, including customer, order, product, payment, location, review, and demographic information.

| Column Name | Description |
| --- | --- |
| `customer_id` | Unique identifier for each customer |
| `order_date` | Date the order was placed |
| `product_id` | Unique identifier for each product |
| `category_id` | Unique identifier for each product category |
| `category_name` | Product category name |
| `product_name` | Name of the product |
| `quantity` | Number of units purchased |
| `price` | Unit price of the product |
| `payment_method` | Payment method used by the customer |
| `city` | Customer city |
| `review_score` | Customer review score |
| `gender` | Customer gender |
| `age` | Customer age |

## ❓ Questions Answered Using SQL

### ✅ Basic Queries:

- Total revenue, total orders, total customers, and average order value
- Total rows imported into the raw table
- First and latest order date
- Most common product categories
- Most used payment methods
- Missing values in each column

### 🔁 Intermediate Queries:

- Monthly sales summary
- Revenue by payment method
- Top-selling products by revenue and quantity
- Revenue by product category
- Low-performing categories
- Sales by city and age group
- Average review score by category

### 🔍 Advanced Queries:

- Month-over-month revenue growth
- Best and worst sales months
- High-value customer grouping using `CASE WHEN`
- Customer-level sales summary
- Product and category performance analysis
- Recommendation query based on revenue and review score

## 📈 Key Insights

- 📦 The highest-revenue category should receive more inventory and marketing support.
- 💰 High-value customers can be targeted with loyalty offers or personalized promotions.
- 🌎 Some cities generate higher revenue and may be good targets for future campaigns.
- 📉 Low-performing categories may need pricing review, product changes, or promotion.
- 💳 Payment method analysis helps show how customers prefer to pay.
- 📅 Monthly sales trends help identify stronger and weaker sales periods.
- ⭐ Categories with good review scores but low revenue may be good promotion opportunities.

## ✅ Power BI Dashboard Highlights

- Total revenue, total orders, total customers, and average order value
- Monthly sales trend
- Revenue breakdown by category and city
- Top products by sales performance
- Customer age group analysis
- Payment method performance
- Review score comparison by category
- Simple filters for category, city, payment method, and date

## 🏁 Conclusion

This project demonstrates how SQL and Power BI can be used together for sales performance analysis. SQL is used to clean the data, calculate KPIs, and answer business questions. Power BI is used to turn the results into clear visuals. The project helps identify sales trends, top products, valuable customers, strong categories, and possible areas for improvement.
