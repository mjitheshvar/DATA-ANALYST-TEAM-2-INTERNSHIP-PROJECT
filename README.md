# DATA-ANALYST-TEAM-2-INTERNSHIP-PROJECT
:::writing{variant="document" id="62841"}
# DataCo Supply Chain – Data Quality Audit

## Project Overview

This project focuses on the data quality audit of the DataCo Supply Chain dataset. The objective is to inspect the dataset, identify missing values and duplicate records, validate important fields, and document data-quality issues before further analysis.

**Project phase:** Data Ingestion, Validation & Exploratory Analysis  
**Role:** Data Quality Audit

## Dataset Information

- Source: DataCo Supply Chain Dataset
- Records: 180,519
- Columns: 53
- Dataset grain: Order-item-level records

## Audit Activities

The following checks were performed or investigated:

1. Missing-value analysis
2. Duplicate-record identification
3. Identifier uniqueness checks
4. Order and delivery status validation
5. Date and shipping-field validation
6. Data type and consistency checks
7. Documentation of data-quality issues

## Preliminary Findings

### 1. Missing Values

Missing values were identified in several columns:

| Column | Missing records |
|---|---:|
| Customer Lname | 8 |
| Customer Zipcode | 3 |
| Order State | 3,004 |
| Order Status | 4,581 |
| Order Zipcode | 148,094 |
| Product Card Id | 3,004 |
| Product Category Id | 4,581 |
| Product Description | 172,934 |
| Shipping date (DateOrders) | 3,004 |
| Shipping Mode | 7,585 |

### 2. Duplicate Records

- Exact duplicate rows: 0
- Order IDs repeat because the dataset contains order-item-level records.
- The `Order Item Id` field requires further investigation because its values do not consistently behave like reliable unique identifiers.

### 3. Status Validation

The `Delivery Status` field contains four documented categories:

- Late delivery
- Advance shipping
- Shipping on time
- Shipping canceled

The `Order Status` field contains unexpected values in addition to the documented order statuses. This requires further validation.

### 4. Data Consistency Issues

Several columns show signs of possible data misalignment or corruption:

- `shipping date (DateOrders)` contains shipping-mode text in some records.
- `Product Status` contains values that do not match its expected binary format.
- `Product Category Id` contains unexpected URL-like values.
- `Order Status` contains unexpected numeric values.

These issues should be investigated against the original source before applying corrections.

## Important Data Cleaning Decisions

- Original data should be preserved.
- Missing values should not be filled without a justified rule.
- Suspicious records should be flagged rather than silently deleted.
- Duplicate order IDs should not automatically be treated as duplicate records.
- Invalid status and date values should be documented.
- Sensitive customer information must be removed or masked before public GitHub publication.

## Repository Status

This repository documents the initial data-quality audit and its preliminary findings. Further work is required to complete the cleaned Excel workbook, detailed validation reports, and final quality checks.

## Expected Deliverables

- Audit summary
- Missing-value analysis
- Duplicate analysis
- Status validation
- Date and shipping validation
- Issue log
- Cleaning decisions
- Cleaned dataset
- Data dictionary

## Conclusion

The initial audit identified missing information, unexpected field values, and potential data-integrity problems. These findings demonstrate why data validation is necessary before conducting supply-chain performance analysis.
