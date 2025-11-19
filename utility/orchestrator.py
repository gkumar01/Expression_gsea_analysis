#!/usr/bin/python3
# -*- coding: utf-8 -*-


import os
import sys
import configparser
import logging
import argparse
import subprocess
from collections import namedtuple

__version__ = "1.0.0"

logging.basicConfig(level=logging.DEBUG)
logger = logging.getLogger("__name__")

CONDA_PREFIX = os.getenv('CONDA_PREFIX')
R_EXE = f"{CONDA_PREFIX}/bin/Rscript"


def setup_parser(args):
    parser = argparse.ArgumentParser(description="Arguments")
    parser.add_argument(
        "--version",
        "-v",
        action="version",
        version="%(prog)s {}".format(__version__),
        help="Display the version and quit",
    )
    parser.add_argument(
        "--input-file",
        "-i",
        help="input data file contains raw data with row as observation",
    )
    parser.add_argument(
        "--config-file",
        "-p",
        help="input data file contains raw data with row as observation",
    )
    parser.add_argument("--output-dir", "-d", 
                        help="output directory"
                        )
    parser.add_argument("--pathway-types",
                        nargs='+',  
                        help="list of pathways")
    return parser


def process_argv(args):
    """Parse CLI arguments and return a named tuple object.
    Args: The command line input
    return: A runInfo tupple
    raises: None.
    """

    parser = setup_parser(args)
    args, unknown_argv = parser.parse_known_args(args)
    args_dict = vars(args)
    attr_list = sorted(args_dict.keys())
    SysInfo = namedtuple("SysInfo", attr_list)
    sys_info = SysInfo(**args_dict)
    logger.info(sys_info)

    return sys_info


def execute_command(command):
    process = subprocess.Popen(command, 
                               stdout=subprocess.PIPE, 
                               stderr=subprocess.PIPE)
    stdout, stderr = process.communicate()
    
    if process.returncode == 0:
        print(f"Command executed successfully: {stdout.decode()}")
    else:
        print(f"Error: {stderr.decode()}")


def trigger_run(args=None):
    """main entry point"""
    ret_code = 0
    msg = "{}".format("Hello")
    logger.info(msg)
    run_info = process_argv(sys.argv[1:])
    logger.info("trigger_main: {}".format(run_info))

    try:
        CONFIG_FILE = run_info.config_file
        CONFIG = configparser.ConfigParser()
        CONFIG.read(CONFIG_FILE)
    except Exception as e:
        print(f"{e}: {CONFIG_FILE}")
        sys.exit(1)


    for type in run_info.pathway_types:
        output_label = "_".join(
            [os.path.basename(run_info.input_file).replace('.tsv',''), type]                        
        )

        # logger.info(output_label)
        cmd = f"{R_EXE} {CONFIG['R_SCRIPT']['pwy_script']} "
        cmd += f"--infile {run_info.input_file} --type {type} "
        cmd += f"--pathway {CONFIG[type]['PATHWAY_RESOURCE']} --label {output_label}"
        cmd += f"--outdir {run_info.output_dir}"
        logger.info(cmd)
        execute_command(cmd)

    return ret_code


if __name__ == '__main__':
    """
    usage:
    python3 ./utility/orchestrator.py \
        --config-file ./config.ini \
        --input-file ./input_data/SRR1027171_tpm.tsv  \
        --pathway-types KEGG REACTOME \
        --output-dir ./output_data/ \
    """
    
    try:
        return_code = trigger_run()
    except SystemExit:
        allowed_exit = ["--version", "-h", "--help"]
        if not any(x not in sys.argv for x in allowed_exit):
            logger.error("error parsing arguments")
            raise
    except KeyboardInterrupt:
        logger.critical("error parsing arguments")
        sys.exit(1)
    except Exception as e:
        exec_type, _, _ = sys.exc_info()
        msg = "{}: {}".format(exec_type.__name__, str(e))
        logger.exception(msg)
        sys.exit(1)
    else:
        sys.exit(return_code)