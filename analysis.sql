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


-- ============================================================
-- MODULE 2: copy-number instability vs MSI (multi-table JOIN)
-- ============================================================
-- Uses the segmented copy-number data (segments.tsv), derived from the
-- Affymetrix SNP 6.0 microarray. Each row is one chromosome segment with
-- a start, end, and copy-number value (0 = normal, + = gain, - = loss).
-- Import once at the sqlite> prompt:
--   .mode tabs
--   .import segments.tsv segments


-- ----- 8. Genomic instability (Fraction of Genome Altered) by MSI -----
-- For each tumor, FGA = (length of altered segments) / (total length).
-- A segment is "altered" if |value| > 0.3 (a real gain or loss).
-- The CTE computes one FGA score per tumor; the outer query joins that
-- score to each tumor's MSI status (segments.sample = clinical.sampleID)
-- and averages it per MSI group.
WITH fga AS (
  SELECT sample,
         SUM(CASE WHEN ABS("value") > 0.3 THEN "end" - start ELSE 0 END) * 1.0
           / SUM("end" - start) AS score
  FROM segments
  GROUP BY sample
)
SELECT c.MSI_updated_Oct62011 AS msi,
       ROUND(AVG(f.score), 3) AS avg_instability,
       COUNT(*) AS n
FROM fga f
JOIN clinical c ON f.sample = c.sampleID
WHERE c.MSI_updated_Oct62011 != ''
GROUP BY c.MSI_updated_Oct62011;
-- Result: MSI-H = 0.044, MSI-L = 0.168, MSS = 0.210 (n = 26 / 29 / 159).
-- MSI-H tumors have ~5x less of their genome altered than MSS:
-- MSI-H is genomically stable (it mutates at the nucleotide level),
-- MSS is chromosomally unstable. The two distinct routes to colorectal cancer.
