# Nashville Housing Data Cleaning: SQL Exploration
**Project Goal:** Transform messy, raw housing data into a standardized format optimized for analysis using MS SQL Server.

##  Data Cleaning Highlights (The "Order of Operations")
In this project, I maintained a specific sequence of operations to preserve data integrity:
1. **Import & Formatting:** Handled initial import errors by converting `SalePrice` from String to Float.
2. **Standardization:** Converted `SaleDate` to a standardized Date format to remove timestamp clutter.
3. **Populating Missing Data:** Used a **Self-Join** to populate missing `PropertyAddress` values *before* splitting the columns.
4. **Parsing Addresses:** Broke out Property and Owner addresses into separate Address, City, and State columns using `SUBSTRING` and `PARSENAME`.
5. **Quality Assurance:** Standardized categorical fields (Yes/No) and utilized **CTEs with Window Functions** (`ROW_NUMBER`) to identify and remove duplicates.
6. **Final Transformation:** Dropped redundant and unformatted columns to prepare the table for visualization.

##  Technical Skills Demonstrated
* **Advanced SQL:** Joins, CTEs, Window Functions, String Manipulation.
* **Data Strategy:** Maintaining data dependency sequences to prevent information loss.
