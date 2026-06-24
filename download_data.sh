#!/usr/bin/env bash
# Download the TCGA Colorectal (COADREAD) data used in this project.
# Source: UCSC Xena (open-access, de-identified TCGA data).
#
# Run from the project folder:  bash download_data.sh

set -e  # stop if any command fails

XENA="https://tcga-xena-hub.s3.us-east-1.amazonaws.com/download/TCGA.COADREAD.sampleMap"

# 1. Clinical data (one row per sample; stage, age, MSI status, etc.)
curl -L -o clinical.tsv "${XENA}/COADREAD_clinicalMatrix"

# 2. Copy-number data, gene-level, derived from the Affymetrix SNP 6.0 microarray.
#    Downloaded gzip-compressed, then unzipped.
curl -L -o cna.tsv.gz "${XENA}/Gistic2_CopyNumber_Gistic2_all_data_by_genes.gz"
gunzip -f cna.tsv.gz

# 3. Segmented copy number (one row per chromosome segment per sample).
#    Used for the genomic-instability (FGA) analysis in Module 2.
curl -L -o segments.tsv.gz "${XENA}/SNP6_nocnv_genomicSegment.gz"
gunzip -f segments.tsv.gz

echo "Done. Files: clinical.tsv, cna.tsv, segments.tsv"
