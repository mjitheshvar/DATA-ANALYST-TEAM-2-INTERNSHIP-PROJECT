# Notebooks Directory

## `01_data_ingestion.ipynb` — Data Ingestion & Source Validation

Loads and validates the canonical raw CSV files from `data/raw/` (extracted from `8gx2fvg2k6-5.zip`):

- `DataCoSupplyChainDataset.csv` (180,519 rows × 53 columns)
- `DescriptionDataCoSupplyChain.csv` (52 rows × 2 columns)

### Key Checks Performed
- Dynamic project root resolution (works from either the repository root or `notebooks/`).
- Byte-size and SHA-256 verification against `data/raw/8gx2fvg2k6-5.zip` when present locally.
- Explicit dimension assertions, duplicate column detection, and schema alignment against the description file.
- Data type inspection, missing-value counts/percentages, whitespace-only string checks, and duplicate-row counts.
- Aggregate-only distributions (no raw customer PII records displayed in outputs).

### Running the Notebook
```bash
jupyter nbconvert --to notebook --execute --inplace notebooks/01_data_ingestion.ipynb
```

Raw dataset files are ignored by Git (`data/raw/*`) and must be placed locally in `data/raw/`.
