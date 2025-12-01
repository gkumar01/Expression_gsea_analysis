# Expression_gsea_analysis
Full Stack portfolio to demonstrate Gene Set enrichment analysis

## Install conda environment and dependencies: 
```
1. conda env create --file environment.yaml
```

## Activate conda environment
```
conda activate expression_analysis
```

## Download Pathway data from below url inside pathway_data directory
```
https://data.broadinstitute.org/gsea-msigdb/msigdb/release/7.5/

Pathway dataset:
a. KEGG: c2.cp.kegg.v7.5.symbols.gmt
b. REACTOME: c2.cp.reactome.v7.5.symbols.gmt
c. IMMUNESig: c7.immunesigdb.v7.5.symbols.gmt
d. MSig: msigdb.v7.5.symbols.gmt
```
## Gene Expression data set 
```

input_data/tablecounts_tpm.csv.
 contains mRNA profiles of 17 breast tumor samples of three different subtypes (TNBC, non-TNBC and HER2-positive) and normal human breast organoids (epithelium) samples (NBS) were sequenced using Illumina HiSeq

Dataset details can be found inside:
https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE52194

```

| Sample-id | sname    | subtype   |
| :-----: | :---: | :---: |
| SRR1027171 | TNBC1   | TNBC   |
| SRR1027172 | TNBC2   | TNBC   |
| SRR1027173 | TNBC3   | TNBC   |
| SRR1027174 | TNBC4   | TNBC   |
| SRR1027175 | TNBC5   | TNBC   |
| SRR1027176 | TNBC6   | TNBC   |
| SRR1027177 | NonTNBC1   | NonTNBC   |
| SRR1027178 | NonTNBC2   | NonTNBC   |
| SRR1027179 | NonTNBC3   | NonTNBC   |
| SRR1027180 | NonTNBC4   | NonTNBC   |
| SRR1027181 | NonTNBC5   | NonTNBC   |
| SRR1027182 | NonTNBC6   | NonTNBC   |
| SRR1027183 | HER2_1   | HER2   |
| SRR1027184 | HER2_2   | HER2   |
| SRR1027185 | HER2_3   | HER2   |
| SRR1027186 | HER2_4   | HER2   |
| SRR1027187 | HER2_5   | HER2   |
| SRR1027188 | NBS1   | Control   |
| SRR1027189 | NBS2   | Control   |
| SRR1027190 | NBS3   | Control   |


## Create Sample TPM files for pathway enrichment
```
check utility/create_sample_data.ipynb

Note: TPM data is left skewed, hence TPM values needs log tranformation to calculate z_score for ranking (r_scripts/pathway_enrichment_script.R)
```
### Percentile dataset created using 17 Breast cancer samples as a background for plotting sample specific NES (Normalized Enrichment Score) to higlight 10 Ten enriched pathway.
```
1. KEGG: ./percentile_data/KEGG_BreastCancer_percentile.csv
2. REACTOME: ./percentile_data/REACTOME_BreastCancer_percentile.csv
3. IMMUNESig: ./percentile_data/IMMUNESig_BreastCancer_percentile.csv

```

## App Generates Enriched Pathways for each sample plotted on the background density NES:

- [KEGG enriched pathways for sample SRR1027183](./fig_out/SRR1027183_tpm_KEGG.pdf)

- [REACTOME enriched pathways for sample SRR1027183](./fig_out/SRR1027183_tpm_REACTOME.pdf)
 