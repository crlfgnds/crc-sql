-- ============================================================
-- Colorectal cancer (TCGA COADREAD): SQL analysis of clinical
-- and microarray-derived copy-number data.
--
-- Run with:  sqlite3 crc.db
-- (after downloading data via download_data.sh and importing,
--  see "Setup" below.)
-- ============================================================

-- ----- Setup: import the clinical table -----
-- These are SQLite dot-commands, not SQL. Run them once at the
-- sqlite> prompt to load the tab-separated file into a table.
-- .mode tabs
-- .import clinical.tsv clinical
-- .headers on
-- .mode column


-- ----- 1. How many samples are in the dataset? -----
SELECT count(*) AS n_samples
FROM clinical;
-- Result: 736 colorectal tumor samples.


-- ----- 2. MSI status distribution -----
-- MSI = microsatellite instability. MSI-H tumors have defective
-- DNA mismatch repair (hypermutated, immunotherapy-responsive).
SELECT MSI_updated_Oct62011, count(*) AS n
FROM clinical
WHERE MSI_updated_Oct62011 != ''
GROUP BY MSI_updated_Oct62011;
-- Result: MSI-H = 35, MSI-L = 38, MSS = 190 (263 samples have a status).
-- ~13% MSI-H, matching the known ~15% in colorectal cancer.


-- ----- 3. Quantify missing data for MSI -----
SELECT count(*) AS missing_msi
FROM clinical
WHERE MSI_updated_Oct62011 = '';
-- Result: 473 samples have no MSI status (473 + 263 = 736, checks out).


-- ----- 4. Does MSI status relate to age? -----
SELECT MSI_updated_Oct62011,
       ROUND(AVG(age_at_initial_pathologic_diagnosis), 1) AS avg_age
FROM clinical
WHERE MSI_updated_Oct62011 != ''
  AND age_at_initial_pathologic_diagnosis != ''
GROUP BY MSI_updated_Oct62011;
-- Result: MSI-H = 75.5, MSI-L = 68.8, MSS = 67.7 years.
-- MSI-H tumors occur in older patients (sporadic MLH1-methylated CRC).


-- ----- 5. BRAF result distribution (note: sparse) -----
SELECT braf_gene_analysis_result, count(*) AS n
FROM clinical
WHERE braf_gene_analysis_result != ''
GROUP BY braf_gene_analysis_result;
-- Result: Abnormal (mutated) = 4, Normal (wild-type) = 33.
-- Only 37 samples tested for BRAF: column is sparsely populated.


-- ----- 6. Data-integration check: do MSI and BRAF overlap? -----
SELECT count(*) AS have_both
FROM clinical
WHERE MSI_updated_Oct62011 != ''
  AND braf_gene_analysis_result != '';
-- Result: 0. MSI and BRAF were measured on disjoint sample sets,
-- so they cannot be cross-tabulated. (A real data-quality limitation.)


-- ----- 7. MSI status by sex -----
SELECT gender, MSI_updated_Oct62011, count(*) AS n
FROM clinical
WHERE MSI_updated_Oct62011 != ''
  AND gender != ''
GROUP BY gender, MSI_updated_Oct62011;
-- Result: MSI-H = 25 female vs 10 male (totals ~equal: 130 vs 133).
-- ~19% of female vs ~7.5% of male tumors are MSI-H (~2.5x enrichment),
-- consistent with sporadic MSI-H CRC skewing older and female.
