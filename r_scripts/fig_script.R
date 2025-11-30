library(optparse)
library(ggplot2)
library(gridExtra)
rm(list = ls(all.names = TRUE))

option_list <- list(
    make_option(
        c("-f", "--infile"), 
        type="character", 
        default="input.txt"
    ),
    make_option(
        c("-b", "--background"), 
        type="character", 
        default="input.txt"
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

#/home/gaurav/miniconda3/envs/expression_analysis/bin/Rscript --vanilla r_scripts/fig_script.R 
#--infile results/SRR1027190_tpm_KEGG.tsv 
#--background percentile_data/KEGG_BreastCancer_percentile.csv  
#--type KEGG --label SRR1027171_KEGG --outdir fig_out

enrich_pathway_tbl <- read.table(opt$infile, header=T, sep="\t", stringsAsFactor=F)
enrich_pathway_tbl <- enrich_pathway_tbl[order(enrich_pathway_tbl$padj),]
enrich_pathway_tbl <- enrich_pathway_tbl[,c('pathway', 'padj', 'NES')]

## Select only significant pathways
enrich_pathway_tbl <- enrich_pathway_tbl[which(enrich_pathway_tbl$padj < 0.01),]
print(head(enrich_pathway_tbl))

background_data <- read.table(opt$background, 
                                header=TRUE, 
                                sep=",", 
                                stringsAsFactor=FALSE,
                                check.names=FALSE)
# print(head(background_data))

# colnames(background_data) <- c('pathway',colnames(background_data)[2:])
colnames(background_data)[1] <- 'pathway'
print(colnames(background_data))

enrich_pathway_tbl <- merge(enrich_pathway_tbl, background_data, 
                            by.x=("pathway"), by.y=("pathway"),
                            all.x=TRUE)


enrich_pathway_tbl <- enrich_pathway_tbl[order(enrich_pathway_tbl$padj),]

print(head(enrich_pathway_tbl,2))
print(dim(enrich_pathway_tbl))

plt_list = list()

for ( i in 1:dim(enrich_pathway_tbl)[1] ){
    print(enrich_pathway_tbl[i,1])
    pathway_label = enrich_pathway_tbl[i, which(colnames(enrich_pathway_tbl) == "pathway")]
    padj_value = enrich_pathway_tbl[i, which(colnames(enrich_pathway_tbl) == "padj")]
    pathway_nes = enrich_pathway_tbl[i, which(colnames(enrich_pathway_tbl) == "NES")]
    percentile_vec <- as.numeric(unlist(enrich_pathway_tbl[i,4:dim(enrich_pathway_tbl)[2]]))
    title_lab = paste0(pathway_label,"\n", "p-value:", signif(padj_value, digit=3))
    print(title_lab)

    d <- density(percentile_vec)
    options(repr.plot.width = 8, repr.plot.height =2)
    plt <- ggplot(data.frame(x=d$x, y=d$y), aes(x,y))
    plt <- plt + geom_density(stat="identity", fill= "blue", alpha=0.3)
    plt <- plt + geom_vline(xintercept = pathway_nes, color = "red", linetype = "dashed")
    plt <- plt + ggtitle(title_lab) +
                    theme(plot.title = element_text(lineheight=.8, face="bold", size=8)) +
                    labs(x='Normalized Enrichment Score', y="") +
                    theme_classic()

    plt_list[[i]] <- plt

}

chunk_size <- 5
split_vector <- split(plt_list, ceiling(seq_along(plt_list)/chunk_size))
print(length(plt_list))
print(length(split_vector))

output_image_file = paste0(opt$outdir,"/",opt$label,".pdf")
pdf(output_image_file)
for(i in 1:length(split_vector)){
    layout=matrix(rep(1:chunk_size,1), nrow=5, byrow=TRUE)
    grid.arrange(grobs=split_vector[[i]], layout_matrix=layout)
}
dev.off()