# DATA-ANALYST-TEAM-2-INTERNSHIP-PROJECT

## E-commerce Delivery & Logistics Performance Analysis — Data Ingestion (Branch: `HARSHAVARDHAN-RAVULLA`)

This branch provides the reproducible data ingestion and initial validation workflow for the **DataCo Smart Supply Chain Dataset**.

### Canonical Source Files (Git-ignored in `data/raw/`)

Extract these files locally from `8gx2fvg2k6-5.zip` into `data/raw/`:

- `DataCoSupplyChainDataset.csv` — **180,519 rows × 53 columns** (order-item grain; 65,752 unique `Order Id` values)
- `DescriptionDataCoSupplyChain.csv` — **52 rows × 2 columns**

Raw files are excluded from Git tracking via `.gitignore` (`data/raw/*`, preserving `data/raw/.gitkeep`).

> **Historical Git Notice:** `data/raw/8gx2fvg2k6-5.zip` was previously committed in `5e622f4` and removed from tracking in `984ab1b`. It remains in earlier Git history and should be reviewed by the repository owner (history was not rewritten).

### Deliverables

- [notebooks/01_data_ingestion.ipynb](notebooks/01_data_ingestion.ipynb) — Ingestion, archive integrity verification, schema alignment, dtype inspection, missing-value summary, and data source validation notes (no customer PII displayed).
- [notebooks/README.md](notebooks/README.md) — Usage instructions for the ingestion notebook.

### Data Source Validation Summary

- Missing cells (CSV source): **336,209 / 9,567,507 (3.51%)** across 4 columns (`Product Description`: 180,519; `Order Zipcode`: 155,679; `Customer Lname`: 8; `Customer Zipcode`: 3).
- Description file mismatch: `Order Zipcode` is missing from `DescriptionDataCoSupplyChain.csv` (52 rows vs 53 columns), and `shipping date (DateOrders)` differs in casing from `Shipping date (DateOrders)`.
- A separate Excel version (`DataCoSupplyChainDataset.xlsx`) was found to contain column-shift and locale date-inversion discrepancies and is **not** used in this project. The side-by-side investigation notebook is preserved outside the repository.
