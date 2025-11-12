#!/usr/bin/python3

import os
import sys
import configparser
import logging


CONDA_PREFIX = os.getenv('CONDA_PREFIX')
R_EXE = f"{CONDA_PREFIX}/bin/Rscript"

try:
    CONFIG_FILE = "/".join([os.getcwd(), "config.ini"])
    CONFIG = configparser.ConfigParser()
    CONFIG.read(CONFIG_FILE)
except Exception as e:
    print(f"{e}: {CONFIG_FILE}")
    sys.exit(1)


def trigger_run(pathway_types):
    for type in pathway_types:
        pathway_data = CONFIG[type]['PATHWAY_RESOURCE']
        r_script = CONFIG['R_SCRIPT']['pwy_script']
        # Rscript ../r_scripts/pathway_enrichment_script.R -
        # -infile SRR1027171_tpm.tsv --pathway KEGG 
        # --outfile ../results/SRR1027171_KEGG_pathway.tsv
        cmd = f'{R_EXE} {r_script} --infile test.tsv '
        cmd += f'--pathway {pathway_data}'
        print(cmd)

    return
