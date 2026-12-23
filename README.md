# DATA-ANALYST-TEAM-2-INTERNSHIP-PROJECT

## Data Cleaning & Public Analysis Dataset (Branch: `HIRAL-PATEL`)

This branch provides the reproducible data cleaning pipeline and de-identified public analysis dataset for the **E-commerce Delivery & Logistics Performance Analysis** project.

### Deliverables

- [Hiral-Patel/01_data_cleaning.ipynb](Hiral-Patel/01_data_cleaning.ipynb) — End-to-end cleaning, structural validation, KPI reconciliation, privacy review, and CSV export validation (no personal customer records displayed in outputs).
- [Hiral-Patel/DataCo_Cleaned_Analysis_Public.csv](Hiral-Patel/DataCo_Cleaned_Analysis_Public.csv) — Reproducible **UTF-8** public analysis dataset (**180,519 rows × 49 columns**, 73.51 MB).

### Source Reconciliation (Excel → Canonical ZIP CSV)

Earlier versions of this branch read `DataCoSupplyChainDataset.xlsx`, which produced 6,145 "structural data issue" rows and locale-flipped dates (e.g., `2018-03-02` instead of `2018-02-03`). That workbook is no longer used.

This pipeline loads `data/raw/DataCoSupplyChainDataset.csv` (extracted from `8gx2fvg2k6-5.zip`; SHA-256 verified against the archive; `latin1` encoding):

| Metric | Old Excel-Based Output | Updated Canonical CSV Output |
|---|---:|---:|
| Rows loaded | 180,519 | **180,519** |
| Structural shift rows removed | 6,145 | **0** (all 180,519 rows structurally valid) |
| Invalid date sequences (`shipping < order`) | Present (locale flip) | **0** (explicit `%m/%d/%Y %H:%M` parsing) |
| Exported rows | 174,374 | **180,519** |
| Exported columns | 44 | **49** |
| Character encoding | Mojibake risk | **UTF-8** (`México`: 13,172; `España`: 3,868; `Japón`: 758) |

### Key Cleaning & Feature Engineering Steps

1. **Explicit date parsing:** `order date (DateOrders)` (`2015-01-01` to `2018-01-31`) and `shipping date (DateOrders)` (`2015-01-03` to `2018-02-06`) parsed with `%m/%d/%Y %H:%M` and exported as ISO `YYYY-MM-DD HH:MM:SS`. Zero parse failures and zero invalid sequences (`Invalid_Date_Sequence = False`).
2. **Minor anomaly handling:** 3 rows where `Customer Zipcode` was missing and numeric ZIP codes appeared in `Customer State` are flagged via `Customer_Zip_Shifted_Flag = True`; those 3 misplaced ZIP strings are masked as `'UNKNOWN'` in `Customer State`.
3. **Whitespace normalization:** `Order Region` (`West of USA `, `US Center `, `South of  USA `) and `Product Name` are trimmed and single-spaced.
4. **Derived analytical fields:**
   - `Actual_Shipping_Days` = `Days for shipping (real)`
   - `Shipping_Delay_Days` = `Days for shipping (real) - Days for shipment (scheduled)`
   - `Is_Cancelled_Order` = `1` if `Delivery Status == 'Shipping canceled'` (`CANCELED` + `SUSPECTED_FRAUD`), else `0`
   - `Calculated_Delivery_Status` derived from `Shipping_Delay_Days` (after separating `Shipping canceled`), **not** from `Late_delivery_risk`
   - `Is_Actual_Late` = `1`/`0` for eligible non-cancelled rows; `NULL` for the `7,754` cancelled rows (the **only** NULLs in the exported CSV)
   - `Order_Weekday` extracted from `order date (DateOrders)`
5. **Valid negative profits retained:** `33,784` negative `Benefit per order` / `Order Profit Per Order` rows are kept as valid loss-making lines. Both columns are identical and vary within `45,902` multi-item orders (item-level profit).

### Verified KPI Summary (Explicit Denominators)

| Metric | Order-Item Rows | Unique Orders (`Order Id`) |
|---|---:|---:|
| Total | 180,519 | 65,752 |
| `Shipping canceled` (`CANCELED` + `SUSPECTED_FRAUD`) | 7,754 (4.30% of all) | 2,855 (4.34% of all) |
| — `Order Status = 'CANCELED'` | 3,692 (2.05% of all) | 1,367 (2.08% of all) |
| — `Order Status = 'SUSPECTED_FRAUD'` | 4,062 (2.25% of all) | 1,488 (2.26% of all) |
| Eligible non-cancelled | 172,765 (95.70% of all) | 62,897 (95.66% of all) |
| Actual Late (`delay > 0`) | 98,977 (**57.29%** of eligible) | 36,048 (**57.31%** of eligible) |
| On Time (`delay == 0`) | 32,196 (18.64% of eligible) | 11,722 (18.64% of eligible) |
| Advance (`delay < 0`) | 41,592 (24.07% of eligible) | 15,127 (24.05% of eligible) |
| Avg Actual / Scheduled / Delay Days (eligible) | 3.50 / 2.93 / 0.57 | — |

### Privacy & Re-identification Review

- **Removed 13 columns:** `Customer Email`, `Customer Fname`, `Customer Lname`, `Customer Password`, `Customer Street`, `Customer Zipcode`, `Customer Id`, `Order Customer Id`, `Latitude`, `Longitude`, `Order Zipcode`, `Product Description`, `Product Image`.
- **Indirect identification (k-anonymity) check:**
  - `Customer Country + State + City + Segment`: 1,683 groups; **53 singleton groups (53 rows)**; 106 groups with size `< 5` (186 rows).
  - Without `Customer City`: 133 groups; 3 groups with size `< 5` (5 rows).
- **Recommendation before external public release:** Consider dropping or coarsening `Customer City` (or suppressing groups with `k < 5`) and rounding timestamps to date-only if strict external de-identification is required.

### Analytical Rules

- `Shipping Mode` is a service tier, **not** a carrier identifier.
- `Late_delivery_risk` is a risk indicator, **not** proof of actual late delivery.
- `shipping date (DateOrders)` is the **shipment** timestamp, **not** a customer delivery timestamp.
