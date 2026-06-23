# Colorectal cancer (TCGA): querying clinical and copy-number data with SQL

A small, reproducible SQL analysis of **The Cancer Genome Atlas (TCGA)
colorectal cohort (COADREAD)**, linking patient clinical features to
**microarray-derived copy-number data**.

The focus is **microsatellite instability (MSI)** — a clinically important
colorectal cancer biomarker. MSI-high (MSI-H) tumors have defective DNA
mismatch repair, are hypermutated, and respond to immunotherapy.

## Data

- **Source:** [UCSC Xena](https://xenabrowser.net/) (open-access, de-identified TCGA data)
- **Clinical** (`clinical.tsv`): one row per tumor sample (stage, age, sex, MSI status, ...)
- **Copy number** (`cna.tsv`): gene-level copy-number values derived from the
  **Affymetrix SNP 6.0 genotyping microarray** (GISTIC2 processed)

Data files are not committed to the repo (they are large / re-downloadable).
Fetch them with:

```bash
bash download_data.sh
```

## Reproduce

```bash
# 1. Download the data
bash download_data.sh

# 2. Build the SQLite database and import the clinical table
sqlite3 crc.db
#   then at the sqlite> prompt:
#   .mode tabs
#   .import clinical.tsv clinical
#   .headers on
#   .mode column

# 3. Run the queries in analysis.sql
```

## Findings

- **736** colorectal tumor samples.
- **MSI distribution:** 35 MSI-H, 38 MSI-L, 190 MSS (~13% MSI-H, matching the
  known ~15% in colorectal cancer). 473 samples have no MSI status recorded.
- **MSI-H is associated with older age:** mean 75.5 yrs (MSI-H) vs 67.7 yrs (MSS).
- **MSI-H is enriched in women:** ~19% of female vs ~7.5% of male tumors are
  MSI-H (~2.5x). Together with the age finding, this matches the profile of
  sporadic, MLH1-methylated, right-sided MSI-H colorectal cancer.
- **Data limitation:** MSI and BRAF were measured on *disjoint* sample sets
  (0 overlap), so they cannot be cross-tabulated — a reminder to check data
  completeness before any joint analysis.

## SQL concepts used

`SELECT`, `FROM`, `WHERE`, `count()`, `AVG()`, `ROUND()`, `AS`, `GROUP BY`
(single and multiple columns), filtering missing values, and basic
data-quality checks.

## Next steps

Join the clinical table to the copy-number table (by sample ID) to test
whether MSI-H tumors are more genomically stable (fewer copy-number
alterations) than MSS tumors.
