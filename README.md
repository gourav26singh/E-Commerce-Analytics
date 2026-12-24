# 🛒 E-Commerce Analytics | End-to-End Data Analytics Project

An end-to-end **E-Commerce Data Analytics Project** built using Python, MySQL, and Power BI to transform raw business data into meaningful insights and support data-driven decision-making.

The project covers the complete data analytics lifecycle, including data cleaning, data quality validation, database management, SQL-based business analysis, KPI reporting, and interactive visualization.

---

## 📌 Project Overview

E-commerce businesses generate large amounts of data through customer registrations, orders, product sales, payments, and product returns.

However, raw data is not always ready for analysis. It may contain missing values, duplicate records, inconsistent formats, and data quality issues.

The objective of this project is to build an end-to-end analytics solution that processes raw e-commerce data, prepares it for analysis, performs business analysis using SQL, and presents insights through Power BI dashboards.

### 🎯 Project Objectives

- Clean and transform raw e-commerce datasets using Python.
- Perform data quality checks and validation.
- Design and manage a relational database using MySQL.
- Load cleaned datasets into MySQL.
- Perform exploratory and business analysis using SQL.
- Create reusable SQL reporting views and KPI queries.
- Develop interactive Power BI dashboards.
- Generate meaningful business insights to support decision-making.

---

## 🛠️ Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data Cleaning and Data Validation |
| Pandas | Data Manipulation and Transformation |
| MySQL | Database Management and SQL Analysis |
| SQL | Business Analysis, KPIs and Reporting |
| Power BI | Interactive Dashboard and Visualization |
| Excel | Data Review and Quality Reports |
| Git & GitHub | Version Control and Project Management |

---

## 📂 Project Structure

```text
E-Commerce-Analytics/
│
├── 01_Business_Requirement/
│
├── 02_Raw_Data/
│   ├── customers.csv
│   ├── orders.csv
│   ├── order_items.csv
│   ├── payments.csv
│   ├── products.csv
│   └── returns.csv
│
├── 03_Data_Cleaning/
│   ├── clean_data.py
│   ├── cleaning_rules.xlsx
│   ├── cleaned_data.xlsx
│   ├── prepare_mysql_data.py
│   ├── reconciliation_check.py
│   └── mysql_ready/
│       ├── Customers.csv
│       ├── Orders.csv
│       ├── Order_Items.csv
│       ├── Payments.csv
│       ├── Products.csv
│       └── Returns.csv
│
├── 04_SQL/
│   ├── 01_database_schema.sql
│   ├── 02_create_tables.sql
│   ├── 03_database_validation.sql
│   ├── 04_test_local_infile.sql
│   ├── 05_enable_local_infile.sql
│   ├── 06_load_cleaned_data.sql
│   ├── 07_test_products_load.sql
│   ├── 08_business_analysis.sql
│   ├── 09_reporting_views.sql
│   └── 10_final_sql_validation.sql
│
├── 05_PowerBI/
│   ├── dashboard.pbix
│   ├── ecommerce_analytics.pbix
│   ├── Lect2.pbix
│   └── visualization.pbix
│
├── 06_Dashboard_Screenshots/
│
├── 07_Business_Insights/
│
├── 08_Data_Quality/
│   ├── data_quality_check.py
│   ├── advanced_data_validation.py
│   └── Data_Quality_Report.xlsx
│
└── README.md
```

---

## 📊 Dataset Description

The project uses six interconnected datasets representing different aspects of an e-commerce business.

| Dataset | Records | Description |
|---|---:|---|
| Customers | 10,000 | Customer information |
| Orders | 50,000 | Order transaction details |
| Order Items | 80,530 | Individual products purchased |
| Products | 800 | Product information and pricing |
| Payments | 50,000 | Payment transaction details |
| Returns | 3,992 | Product return information |

**Total Records:** 195,322

*Note: These are the raw dataset record counts.*

---

## ⚙️ Project Workflow

### 1. Data Understanding

- Explore the raw datasets.
- Understand the relationship between different tables.
- Identify important business attributes.
- Examine missing values and duplicate records.

### 2. Data Cleaning Using Python

Python and Pandas are used to prepare the raw datasets for analysis.

Activities include:

- Handling missing values.
- Identifying duplicate records.
- Standardizing data formats.
- Handling inconsistent data.
- Preparing cleaned datasets.
- Exporting data into Excel and MySQL-ready CSV files.

**Main Files:**
- `clean_data.py`
- `prepare_mysql_data.py`
- `reconciliation_check.py`

### 3. Data Quality Validation

Data quality checks are performed to evaluate the reliability of the datasets.

Validation includes:

- Duplicate record checks.
- Missing value analysis.
- Primary key validation.
- Data consistency checks.
- Dataset profiling.
- Data quality reporting.

**Main Files:**
- `data_quality_check.py`
- `advanced_data_validation.py`
- `Data_Quality_Report.xlsx`

### 4. Database Development Using MySQL

A relational database named `ecommerce_analytics` is created to store the cleaned datasets.

The database contains six major tables:

- Customers
- Products
- Orders
- Order_Items
- Payments
- Returns

Activities include:

- Database schema creation.
- Table creation.
- Primary and foreign key relationships.
- Loading cleaned CSV files into MySQL.
- Database validation.
- Final data reconciliation.

### 5. SQL Business Analysis

SQL is used to answer important business questions and generate analytical reports.

Analysis includes:

- Executive KPIs.
- Sales and revenue analysis.
- Customer performance analysis.
- Product performance analysis.
- Payment analysis.
- Return analysis.
- Monthly sales analysis.
- Profit and gross margin analysis.

Reusable reporting views are also created to simplify business reporting.

### 6. Power BI Dashboard Development

Power BI is used to visualize business performance and transform analytical results into interactive reports.

The project includes Power BI `.pbix` files for dashboard development and visualization.

*Dashboard screenshots and final report documentation can be added to the respective project folders.*

---

## 📈 Business Questions

The project focuses on answering important business questions, such as:

**Sales Analysis**
- What is the total revenue generated?
- What is the monthly sales trend?
- What is the average order value?
- Which products generate the highest revenue?

**Customer Analysis**
- How many customers are registered?
- Who are the top-performing customers?
- Which customers generate the highest revenue?
- How frequently do customers place orders?

**Product Analysis**
- Which product categories perform best?
- Which products generate the highest profit?
- What are the top-selling products?
- Which products have lower profit margins?

**Payment Analysis**
- Which payment methods are most commonly used?
- What is the total payment value?
- What is the distribution of payment statuses?

**Return Analysis**
- How many products are returned?
- What are the major reasons for product returns?
- What is the total refund amount?

---

## 💻 Installation & Setup

### Prerequisites

Install the following tools before running the project:

- Python 3.x
- MySQL Server 8.0 or compatible version
- MySQL Workbench
- Microsoft Power BI Desktop
- Git

### Step 1: Clone the Repository

```bash
git clone https://github.com/gourav26singh/E-Commerce-Analytics.git
```

Navigate into the project folder:

```bash
cd E-Commerce-Analytics
```

### Step 2: Install Python Dependencies

```bash
pip install pandas openpyxl
```

### Step 3: Run Data Cleaning

Navigate to the data cleaning folder and execute:

```bash
python clean_data.py
```

Run the MySQL data preparation script:

```bash
python prepare_mysql_data.py
```

Run the reconciliation check:

```bash
python reconciliation_check.py
```

### Step 4: Setup MySQL Database

Open MySQL Workbench and execute the SQL files in the following order:

1. `01_database_schema.sql`
2. `02_create_tables.sql`
3. `03_database_validation.sql`
4. Configure data loading as required.
5. `06_load_cleaned_data.sql`
6. `08_business_analysis.sql`
7. `09_reporting_views.sql`
8. `10_final_sql_validation.sql`

**Important:** The data-loading SQL script uses local MySQL file paths. Update the CSV file paths according to your system before executing it. MySQL server file permissions and `local_infile` settings may also need configuration depending on the loading method.

### Step 5: Run Data Quality Checks

Execute:

```bash
python data_quality_check.py
```

For advanced validation:

```bash
python advanced_data_validation.py
```

### Step 6: Open Power BI Dashboard

1. Open Power BI Desktop.
2. Navigate to the `05_PowerBI` folder.
3. Open the relevant `.pbix` file.
4. Configure the data source if required.
5. Refresh the data to explore the reports.

---

## 📁 Project Deliverables

| Deliverable | Description |
|---|---|
| Cleaned Datasets | Prepared datasets for analysis |
| MySQL Database | Structured relational database |
| SQL Scripts | Business analysis and reporting queries |
| Data Quality Report | Data validation and profiling |
| Power BI Reports | Interactive business visualizations |
| Business Insights | Analytical findings and recommendations |

---

## 🧠 Skills Demonstrated

- Data Cleaning and Preprocessing
- Exploratory Data Analysis (EDA)
- Data Quality Assessment
- Python Programming
- Pandas Data Manipulation
- Relational Database Design
- MySQL and SQL Query Writing
- Business Intelligence
- KPI Development
- Data Visualization
- Analytical Problem Solving
- Business Reporting

---

## 👨‍💻 Author

**Gourav Singh Bhadoriya**

Data Analyst | Python | SQL | Power BI | Excel

- **GitHub:** [@gourav26singh](https://github.com/gourav26singh)
- **LinkedIn:** [Gourav Bhadoriya](https://www.linkedin.com/in/gourav-bhadoriya26/)

---

⭐ If you find this project useful, consider giving this repository a star!

**Built with Python, MySQL, and Power BI.**
