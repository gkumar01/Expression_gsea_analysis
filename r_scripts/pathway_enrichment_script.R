library(optparse)
library(fgsea)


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
        c("-o", "--outfile"),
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
cat(opt$infile,"\n")
print(opt)