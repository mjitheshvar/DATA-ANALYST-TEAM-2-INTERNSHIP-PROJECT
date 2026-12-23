# DATA-ANALYST-TEAM-2-INTERNSHIP-PROJECT

## Data Dictionary — DataCo Smart Supply Chain Dataset (Branch: `BUCHUPALLE-HARSHITHA`)

This branch maintains the verified data dictionary for the **E-commerce Delivery & Logistics Performance Analysis** project.

### Deliverable

- [Data Dictionary.xlsx](Data%20Dictionary.xlsx) containing three sheets:
  1. **`Source_Data_Dictionary`** — All **53 original columns** of `DataCoSupplyChainDataset.csv` (canonical ZIP CSV, 180,519 rows × 53 columns), including entity group, field role (identifier vs. measurement vs. attribute vs. PII), raw CSV dtype, recommended data type, missing counts/percentages (denominator = 180,519 rows), unique value counts, description-file alignment status, corrected descriptions, non-PII example values, logical relationships, and public-release status.
  2. **`Overview_and_Notes`** — Governance notes covering dataset grain, Excel-vs-CSV source discrepancy, schema mismatches, corrections made, privacy protections, logical-vs-DB-enforced relationship disclaimers, and project-wide analytical definitions.
  3. **`Analysis_Derived_Fields`** — Clear separation between the original 53-column source dataset and derived/validation fields created downstream during data cleaning.

### Key Verified Findings & Corrections

- **52 vs. 53 fields mismatch:** `DescriptionDataCoSupplyChain.csv` lists 52 entries; `Order Zipcode` is missing from it.
- **Field-name casing mismatch:** Main CSV column is `shipping date (DateOrders)` (lowercase `s`) vs. `Shipping date (DateOrders)` (uppercase `S`) in the description file.
- **Corrected field descriptions:** `Customer State`, `Customer Street`, `Latitude`, `Longitude`, `Product Description`, `Product Image`, `Order Item Cardprod Id`, `Order Zipcode`, `Delivery Status`, and `Product Status`.
- **Minor CSV anomalies documented:**
  - `Order Zipcode` missingness (155,679 / 180,519 = 86.24%) is structural: 100% populated for US orders (`Estados Unidos`, 24,840 rows) and 100% NULL for non-US orders.
  - `Customer State` contains numeric ZIP codes on 3 rows (`95758` ×2, `91732` ×1) corresponding exactly to the 3 missing `Customer Zipcode` values.
  - `Product Status` is constant `0` across all 180,519 rows.
  - `Order Region` has trailing/double whitespace in `West of USA `, `US Center `, and `South of  USA `.
  - `Benefit per order` and `Order Profit Per Order` are identical and vary within 45,902 multi-item orders (order-item-level profit, not repeated order totals).
- **Privacy:** Direct customer PII examples (`Customer Fname`, `Customer Lname`, `Customer Street`) are redacted (`<Redacted>`). Relationships documented are logical observations, not database-enforced constraints.
- **Analytical rules:** `Shipping Mode` is a service tier (not a carrier); `Late_delivery_risk` is a risk indicator (not proof of actual late delivery); `shipping date (DateOrders)` is a shipment timestamp (not customer delivery).
