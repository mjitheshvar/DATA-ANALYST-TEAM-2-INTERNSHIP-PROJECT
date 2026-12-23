# DataCo Smart Supply Chain — Data Quality Audit (Branch: `LIYANA-KM`)

## Project Overview

This branch contains the complete **Data Quality Audit** for the **E-commerce Delivery & Logistics Performance Analysis** project. The audit inspects schema integrity, missing values, duplicates, data types, date sequences, categorical/numeric anomalies, and structural issues **directly against the canonical source CSV**.

## Canonical Source Dataset

- **Source file:** `DataCoSupplyChainDataset.csv` (extracted from `8gx2fvg2k6-5.zip`; `latin1` encoding)
- **Description file:** `DescriptionDataCoSupplyChain.csv` (52 rows × 2 columns)
- **Dimensions:** **180,519 rows × 53 columns** (9,567,507 total cells)
- **Grain:** Order-item line level (`180,519` unique `Order Item Id` values across `65,752` unique `Order Id` values; avg `2.75` items/order; `20,652` unique `Customer Id` values)

> **Source Reconciliation Note:** Earlier preliminary audit figures (7,585 shifted rows, 31,552 invalid date sequences, 63,663 unique orders, missing `Order Status`/`Shipping Mode`/`Order State`/`Product Card Id`/`Product Category Id`/`shipping date`) originated from a separately obtained Excel file (`DataCoSupplyChainDataset.xlsx`) containing column-shift corruption and locale date-inversion bugs. All findings below and inside the updated workbook are recalculated directly from the **canonical ZIP CSV**.

## Deliverables

- [Week1_data quality audit copy.xlsx](Week1_data%20quality%20audit%20copy.xlsx) — Updated 7-sheet audit workbook:
  1. `AuditOverview` — Source metadata, summary KPIs, and side-by-side Excel-vs-CSV reconciliation table.
  2. `AuditSummary` — Complete 53-column audit (dtypes, non-null, missing counts & percentages with denominator = 180,519, whitespace-only counts, unique counts, missingness classification, and notes).
  3. `IssueLog` — 14 documented findings (`DQ-01` to `DQ-14`) with exact affected counts, denominators, severity, old Excel comparison, and recommended rules.
  4. `Duplicates_and_Keys` — Exact duplicate checks, key uniqueness, functional dependencies, and item-level profit proof.
  5. `Date_and_Shipping_Audit` — Date parsing checks, invalid sequence checks, cancellation breakdown, and order-item vs. unique-order delivery rates.
  6. `Categorical_and_Numeric` — Ranges, distributions, negative values, formatting/whitespace, and encoding checks.
  7. `Scope_and_Limitations` — Audit scope, unavailable project fields, privacy guidance, and next-stage rules.

## Key Verified Findings (Canonical CSV)

### 1. Missing Values (336,209 / 9,567,507 cells = 3.51%)

Only **4 of 53 columns** contain missing values (denominator = 180,519 rows):

| Column | Missing Count | Missing % | Classification |
|---|---:|---:|---|
| `Product Description` | 180,519 | 100.00% | Unpopulated column (drop) |
| `Order Zipcode` | 155,679 | 86.24% | Structural missingness: 100% populated for US orders (`24,840/24,840`), 100% NULL for non-US orders |
| `Customer Lname` | 8 | 0.0044% | Genuine missingness (direct PII — drop from public dataset) |
| `Customer Zipcode` | 3 | 0.0017% | Structural swap anomaly (ZIP codes `95758` ×2 and `91732` shifted into `Customer State` with `Customer City = 'CA'`) |

### 2. Duplicates & Key Integrity

- **Exact duplicate rows:** `0`
- **`Order Item Id`:** `180,519` unique values (reliable primary key)
- **`Order Id`:** `65,752` unique values (repeats legitimately across multi-item orders)
- **`Benefit per order` == `Order Profit Per Order`** (max diff `0.0`); varies inside `45,902` multi-item orders — **order-item-level profit**, not a repeated order total.
- **`Sales per customer` == `Order Item Total`** (max diff `0.0`).

### 3. Date, Shipping & Cancellation Validation

- **Explicit `%m/%d/%Y %H:%M` parsing:** `0` parse failures (`NaT`) and `0` rows where `shipping date (DateOrders) < order date (DateOrders)`.
- **Important:** `shipping date (DateOrders)` is the **shipment** timestamp, not a customer delivery timestamp.
- **Cancellation nuance:** `Delivery Status = 'Shipping canceled'` (`7,754` rows / `2,855` orders; `4.30%` of rows, `4.34%` of orders) combines `Order Status = 'CANCELED'` (`3,692` rows / `1,367` orders) **and** `SUSPECTED_FRAUD` (`4,062` rows / `1,488` orders).
- **Actual late delivery rate** (`Shipping_Delay_Days = real - scheduled > 0`, excluding `Shipping canceled`):
  - Order-item rows: `98,977 / 172,765` = **57.29%**
  - Unique orders: `36,048 / 62,897` = **57.31%**
- **`Late_delivery_risk`** is a separate risk indicator (not proof of actual late delivery, though it matches actual late status in this snapshot).

### 4. Other Data Quality Issues

- **Whitespace:** `Order Region` has trailing/double spaces in `'West of USA '`, `'US Center '`, and `'South of  USA '`. `Product Name` also contains trailing spaces.
- **Zero-variance fields:** `Product Status` is constant `0` across all 180,519 rows; `Customer Email` and `Customer Password` are masked constants (`'XXXXXXXXX'`).
- **Valid negatives:** `Benefit per order` has `33,784` negative rows (valid unprofitable lines — retain).
- **Leading zeros:** Numeric parsing drops leading zeros on `75,508` `Customer Zipcode` rows and `1,087` `Order Zipcode` rows.
- **Schema mismatch:** `DescriptionDataCoSupplyChain.csv` has 52 rows vs. 53 columns (missing `Order Zipcode`, casing mismatch on `Shipping date (DateOrders)`).

## Scope, Limitations & Privacy

- Unavailable fields: carrier identifier (`Shipping Mode` is a service tier, **not** a carrier), customer delivery timestamp, promised delivery date, verified warehouse-to-destination distance, delivery fee, and customer delivery ratings.
- No personal customer records or names are displayed in this audit workbook.
- Direct PII (`Customer Fname`, `Customer Lname`, `Customer Street`, `Customer Email`, `Customer Password`) and quasi-PII (`Customer Id`, `Order Customer Id`, `Customer Zipcode`, `Latitude`, `Longitude`) should be removed from public datasets.
