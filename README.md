# DATA-ANALYST-TEAM-2-INTERNSHIP-PROJECT

## SQL Implementation — PostgreSQL (Branch: `MAYURI-MANGADE`)

This branch contains the PostgreSQL-compatible SQL implementation for the **E-commerce Delivery & Logistics Performance Analysis** project.

### Source Table Dependency

- **Database:** `ecommerce_logistics_db`
- **Table:** `public.dataco_cleaned_analysis`
- **Expected Source CSV:** `Hiral-Patel/DataCo_Cleaned_Analysis_Public.csv` (rebuilt from the canonical `DataCoSupplyChainDataset.csv` in `8gx2fvg2k6-5.zip`)
  - **180,519 order-item rows** (`65,752` unique `Order Id` values)
  - **172,765 eligible non-cancelled rows** (`62,897` unique orders)
  - **49 columns** (UTF-8 encoded, PII removed)

> **Execution Status Notice:** No live PostgreSQL server was available during this review. All **47 queries** were:
> 1. **Statically validated** for PostgreSQL compatibility (exact quoted column names matched 33/33 against the 49-column cleaned CSV, `::numeric` casts added before `ROUND(AVG(...), 2)`, balanced parentheses, UTF-8 without BOM, zero carrier mislabeling).
> 2. **Cross-checked on core metrics** using an equivalent in-memory SQLite load of `Hiral-Patel/DataCo_Cleaned_Analysis_Public.csv`.
>
> **Important:** The previously uploaded screenshots (`1.png`–`10.png`) are preserved untouched from the earlier 174,374-row Excel-based run. They do **not** represent outputs of the updated 47-query script. Re-execute `Ecommerce_Logistics_SQL_Queries.sql` in PostgreSQL/pgAdmin after loading the canonical 180,519-row CSV and replace screenshots after execution.

### Deliverables

- [Ecommerce_Logistics_SQL_Queries.sql](Ecommerce_Logistics_SQL_Queries.sql) — 47 PostgreSQL-compatible queries organized into 10 sections.
- `1.png`–`10.png` — Preserved historical screenshots from the prior run (pending re-execution on the canonical dataset).

### Query Sections (47 Total)

| Section | Queries | Purpose |
|---|---|---|
| 1. Basic Exploration | Q01–Q10 | Schema preview, row vs. unique-order grain, distinct dimensions, corrected top/bottom 10 products by `SUM("Sales")`, date ranges, and QA flags |
| 2. Filtering | Q11–Q20 | Separate filters for `Late_delivery_risk` (risk indicator) vs. actual late delivery, shipping modes, markets, sales thresholds, `CANCELED` vs. non-cancelled, `ILIKE` search, and `'Estados Unidos'` |
| 3. Aggregations | Q21–Q30 | Profit grain verification (`Order Profit Per Order` is item-level), overall sales/discounts/profit, avg shipping days (excluding cancelled!), status shares, market/category/segment/payment/monthly summaries |
| 4. Delivery Performance | Q31–Q34 | Actual late/on-time/advance rates from `Shipping_Delay_Days` at both order-item and unique-order grain, reconciliation vs. `Late_delivery_risk`, delay distribution |
| 5. Order Cancellations | Q35–Q36 | Breakdown separating `Order Status = 'CANCELED'` vs. `'SUSPECTED_FRAUD'` vs. `Delivery Status = 'Shipping canceled'` with explicit denominators |
| 6. Regional Analysis | Q37–Q39 | Market, all 23 `Order Region` values, and top 15 `Order Country` destinations with cancellation rate, actual late rate, avg shipping days, and avg delay |
| 7. Shipping-Mode Analysis | Q40 | Service-tier delivery metrics (`Standard Class`, `Second Class`, `First Class`, `Same Day` — **not** carrier identifiers) |
| 8. Weekday Analysis | Q41 | Order volume, cancellation rate, actual late rate, and avg shipping/delay days across `Order_Weekday` |
| 9. Product-Category & Department | Q42–Q43 | Category and department sales, item-level profit, cancellation rate, actual late rate, and avg delay |
| 10. Advanced Queries, CTEs & KPI Summary | Q44–Q47 | Multi-CTE joins, `RANK()` window function within markets, Shipping Mode × Market matrix, and Executive KPI Summary (previously missing section) |

### Key Corrections Made vs. Original SQL File

- Added the previously missing **KPI Summary** section (expanded total from 36 executed queries to 47 well-structured queries across 10 sections).
- Fixed **Q07 (Top 10 Products by Sales)** to `GROUP BY "Product Name"` and `SUM("Sales")` instead of sorting individual line items.
- Cast `AVG(...)` to `::numeric` before `ROUND(..., 2)` for PostgreSQL compatibility.
- Excluded `Delivery Status = 'Shipping canceled'` from average shipping duration, delay, and actual late-delivery rate calculations.
- Separated **actual late delivery** (`Shipping_Delay_Days > 0` on eligible non-cancelled records) from **`Late_delivery_risk`** (risk indicator).
- Verified **`Order Profit Per Order`** equals `Benefit per order` and varies within `45,902` multi-item orders (item-level metric — no double-counting on `SUM`).
- Corrected US country filter to include Spanish label `'Estados Unidos'`.
- Added explicit notes explaining why **distance analysis** (no verified origin/warehouse coordinates) and **carrier analysis** (no carrier identifier) are not implemented.

### Verified Cross-Check Highlights (SQLite Equivalent on Canonical CSV)

- Total order-item rows: **180,519** | Unique orders: **65,752**
- Eligible non-cancelled rows: **172,765** | Actual late rate (eligible): **57.29%** (`98,977 / 172,765`)
- `Shipping canceled` rows: **7,754** (`CANCELED`: `3,692` + `SUSPECTED_FRAUD`: `4,062`)
- Avg actual / scheduled / delay days (eligible): **3.50 / 2.93 / 0.57**
- Actual late rate by Shipping Mode (eligible): `First Class` **100.00%**, `Second Class` **79.83%**, `Same Day` **47.93%**, `Standard Class` **39.77%**
- Actual late rate by Market (eligible): `Europe` **57.69%**, `USCA` **57.41%**, `Pacific Asia` **57.38%**, `LATAM` **56.87%**, `Africa` **56.84%**
