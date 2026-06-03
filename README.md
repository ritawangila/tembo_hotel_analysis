# Tembo Hotel Analysis

## Project Overview
Tembo Hotel Analysis evaluates hotel operations to identify inefficiencies and uncover revenue leakage. The project uses SQL-based analysis and business intelligence to turn raw booking data into actionable operational insights.

## Repository Structure
- `Tembo hotel.sql` — Data Cleaning, Transformation, and Analysis
- `tembohotelBi.pbix` — Interactive Power BI Dashboard
- `tembo_hotel report.pptx` — Executive Presentation

## Data Cleaning & Transformation
The SQL script was heavily utilized to clean raw booking data, handle missing values, and transform columns into structured tables for reporting. This process ensures the dataset is reliable and optimized for metric calculations and dashboard consumption.

## Key Analytics & SQL Highlights
The analysis covers operational metrics such as occupancy averages, guest insights, and staff department performance. These metrics help reveal where hotel operations can be improved and where revenue is at risk.

```sql
CREATE VIEW revenue_summary_rooms AS
SELECT
    room_type,
    SUM(total_amount) AS revenue_by_room_type
FROM cleaned_bookings_final
GROUP BY room_type;
```

## Power BI Dashboard
The data was connected to Power BI to build interactive dashboards for visual tracking of operational gaps. This dashboard supports exploration of occupancy trends, guest behavior, and departmental performance.

## Report
The repository also contains a presentation that gives a high-level summary of the analysis and recommendations. It is designed for executive review and supports fast decision making.