library(optparse)
library(fgsea)
library(ggplot2)
library(dplyr)
library(data.table)
rm(list = ls(all.names = TRUE))


# Function: Adjacency matrix to list -------------------------
matrix_to_list <- function(pws){
  pws.l <- list()
  for (pw in colnames(pws)) {
    pws.l[[pw]] <- rownames(pws)[as.logical(pws[, pw])]
  }
  return(pws.l)
}

## Function: prepare_gmt --------------------------------------
prepare_gmt <- function(gmt_file, genes_in_data, savefile = FALSE){
  print(gmt_file)
  
  # Read in gmt file
  gmt <- gmtPathways(gmt_file)
  hidden <- unique(unlist(gmt))
  
  #print(names(gmt)) # gene_symbol
  # Convert gmt file to a matrix with the genes as rows and for each go annotation (columns) the values are 0 or 1
  mat <- matrix(NA, dimnames = list(hidden, names(gmt)),
                nrow = length(hidden), ncol = length(gmt))
  for (i in 1:dim(mat)[2]){
    mat[,i] <- as.numeric(hidden %in% gmt[[i]])
  }
  
  #Subset to the genes that are present in our data to avoid bias
  hidden1 <- intersect(genes_in_data, hidden)
  mat <- mat[hidden1, colnames(mat)[which(colSums(mat[hidden1,])>5)]] # filter for gene sets with more than 5 genes annotated
  # And get the list again
  final_list <- matrix_to_list(mat) # for this we use the function we previously defined
  
  if(savefile){
    saveRDS(final_list, file = paste0(gsub('.gmt', '', gmt_file), '_subset_', format(Sys.time(), '%d%m'), '.RData'))
  }
  
  print('Wohoo! .gmt conversion successfull!:\n')
  return(final_list)
}

option_list <- list(
    make_option(
        c("-f", "--infile"), 
        type="character", 
        default="input.txt"
    ),
    make_option(
        c("-p", "--pathway"),
        type="character",
        action="store_true",
        default=FALSE
    ),
    make_option(
        c("-t", "--type"),
        type="character",
        action="store_true",
        default=FALSE
    ),
    make_option(
        c("-o", "--outdir"),
        type="character",
        action="store_true",
        default=FALSE
    ),
    make_option(
        c("-l", "--label"),
        type="character",
        action="store_true",
        default=FALSE
    ),
    make_option(
        c("-v", "--verbose"),
        action="store_true", 
        default=FALSE)
)

opt <- parse_args(OptionParser(option_list=option_list)) 
print(opt)
############################################
# 1. Read Input expression data file
############################################
tpm_expression_tbl <- read.table(opt$infile, 
                              header=TRUE,
                              colClasses = c("character", "numeric"), 
                              sep="\t", stringsAsFactor=FALSE)

print(head(tpm_expression_tbl))
print(dim(tpm_expression_tbl))

expression_gene_list <- unique(tpm_expression_tbl$Gene)
bg_genes <- prepare_gmt(opt$pathway, expression_gene_list, savefile = FALSE)
print(length(bg_genes))
print(head(bg_genes))

# mean_val <- round(mean(tpm_expression_tbl$TPM),4)
# sd_val <- round(sd(tpm_expression_tbl$TPM),4)
# cat(paste0("Mean:",mean_val," STD:",sd_val,"\n"))
# tpm_expression_tbl$z_score <- sapply(tpm_expression_tbl$TPM, function(x){ (x - mean_val)/ sd_val})

# Z-score normalization is considered a centering and variance stabilization method.
tpm_log = sapply(tpm_expression_tbl$TPM, function(x){log2(x + 1)})
tpm_log_median_val = round(median(tpm_log),4)
tpm_log_sd_val = round(sd(tpm_log),4)
tpm_expression_tbl$z_score <- sapply(tpm_log, function(x){ (x - tpm_log_median_val)/ tpm_log_sd_val})
tpm_expression_tbl$p_val <-  2*pnorm(abs(tpm_expression_tbl$z_score), lower.tail=FALSE) # Two-tail
tpm_expression_tbl$rank <- sign(tpm_expression_tbl$z_score)*(-log10(tpm_expression_tbl$p_val)) 
# print(head(tpm_expression_tbl))
# print(dim(tpm_expression_tbl))
# Remove duplicate genes and keep 
# tpm_expression_tbl <- tpm_expression_tbl %>% distinct(Gene, .keep_all=TRUE) %>% arrange(rank)
tpm_expression_tbl <- tpm_expression_tbl[order(tpm_expression_tbl$Gene,-tpm_expression_tbl$rank),]
# print(head(tpm_expression_tbl))
tpm_expression_tbl <- tpm_expression_tbl[!duplicated(tpm_expression_tbl$Gene),]
tpm_expression_tbl <- tpm_expression_tbl[order(-tpm_expression_tbl$rank),]
print(head(tpm_expression_tbl))
print(dim(tpm_expression_tbl))

## It seems like some genes have a ranking of infinity. 
## This is due to the fact that some p-values were really small, 
## so computing -log10(p-value) returned infinity.
max_rank <- max(tpm_expression_tbl$rank[is.finite(tpm_expression_tbl$rank)])
min_rank <- min(tpm_expression_tbl$rank[is.finite(tpm_expression_tbl$rank)])
print(max_rank)
print(min_rank)
tpm_expression_tbl$rank[which(tpm_expression_tbl$rank > max_rank)] = max_rank * 10
tpm_expression_tbl$rank[which(tpm_expression_tbl$rank < min_rank)] = min_rank * 10

print(head(tpm_expression_tbl, 3))
print(tail(tpm_expression_tbl, 3))
print(head(bg_genes))

gene_rank=as.vector(tpm_expression_tbl$rank)
names(gene_rank)=tpm_expression_tbl$Gene
print(head(gene_rank))

GSEA_result <- fgseaMultilevel(pathways = bg_genes, # List of gene sets to check
                 stats = gene_rank, #Name vector
                 scoreType = 'std', # in this case we have both pos and neg rankings. if only pos or neg, set to 'pos', 'neg'
                 minSize = 50,
                 maxSize = 500,
                 eps = 0,
                 nPermSimple = 10000)

GSEA_result <- GSEA_result[order(padj)]
GSEA_result <- na.omit(GSEA_result)
data.table::fwrite(GSEA_result,
  file=paste0(opt$outdir,'/',opt$label,'.tsv'),
  sep = "\t", sep2 = c("", " ", ""), 
)

# print(head(GSEA_result))

# topPathwaysUp <- GSEA_result[ES > 0][head(order(pval), n = 15), pathway]
# topPathwaysDown <- GSEA_result[ES < 0][head(order(pval), n = 15), pathway]
# topPathways <- c(topPathwaysUp, rev(topPathwaysDown))

# print(topPathways)

# # Select only independent pathways, removing redundancies/similar pathways
# collapsedPathways <- collapsePathways(GSEA_result[order(pval)][pval < 0.05], bg_genes, gene_rank)
# mainPathways <- GSEA_result[pathway %in% collapsedPathways$mainPathways][order(-NES), pathway]

# out_enrichment_fig = paste0(opt$outdir,'/',opt$label,'.png')
# png(out_enrichment_fig, width = 800, height = 600, units = "px", res = 150)
# plotEnrichment(bg_genes[[head(GSEA_result[order(padj), ], 1)$pathway]],
#                gene_rank) + 
#   labs(title = head(GSEA_result[order(padj), ], 1)$pathway)
# dev.off()

# png(gsub('.png','-1.png',opt$outfile), width = 800, height = 600, units = "px", res = 150)
# plotGseaTable(bg_genes[mainPathways], gene_rank, GSEA_result, gseaParam = 0.5)
# dev.off()