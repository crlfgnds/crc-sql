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
- **Segmented copy number** (`segments.tsv`): one row per chromosome segment per
  sample (start, end, copy-number value), from the same SNP 6.0 microarray. Used
  for the genomic-instability analysis.

Data files are not committed to the repo (they are large / re-downloadable).
Fetch them with:

```bash
bash download_data.sh
```

## Reproduce

```bash
# 1. Download the data
bash download_data.sh

# 2. Build the SQLite database and import the tables
sqlite3 crc.db
#   then at the sqlite> prompt:
#   .mode tabs
#   .import clinical.tsv clinical
#   .import segments.tsv segments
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
- **MSI-H tumors are genomically stable; MSS are not.** Fraction of genome
  altered: **MSI-H = 0.044, MSI-L = 0.168, MSS = 0.210** (~5x more of the genome
  altered in MSS). This reflects the two distinct routes to colorectal cancer:
  MSI-H mutates at the nucleotide level (intact chromosomes), MSS is
  chromosomally unstable (large gains/losses).

## SQL concepts used

`SELECT`, `FROM`, `WHERE`, `count()`, `SUM()`, `AVG()`, `ROUND()`, `ABS()`, `AS`,
`GROUP BY` (single and multiple columns), `CASE WHEN` (conditional aggregation),
a CTE (`WITH ... AS`), and a multi-table **`JOIN`** (`segments.sample =
clinical.sampleID`).

## Next steps

- Focal driver analysis: compare specific colorectal-cancer copy-number drivers
  (MYC amplification, SMAD4/18q loss, TP53/17p loss) between MSI-H and MSS.
- Visualization: boxplot of the instability score by MSI status; copy-number
  heatmap ordered by subtype.
