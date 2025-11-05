#!/usr/bin/python3

import os
import sys
import streamlit as st
import numpy as np
import logging 

logger = logging.getLogger('my_app_logger')
logger.setLevel(logging.DEBUG)

def test_function():
    msg='{}'.format("Hello")
    
    return msg


def run_app():
    retcode = 0

    st.title("Upload Expression tab seperated expression File containing TPM values")
    files = st.file_uploader("Choose file:",
                             type="tsv",
                             accept_multiple_files=False)
    
    tab_button = st.container(horizontal=True, 
                              border=False,
                              horizontal_alignment="left",
                              height=200)
    d = tab_button.button(f"Reactome Pathway GSEA" , on_click=test_function)
    st.write(f"{d}")
    tab_button.button(f"miSigDB Pathway GSEA", on_click=test_function)
    
    return retcode


if __name__ == '__main__':
    # '''streamlit run app.py '''

    try:
        retcode = run_app()
    except SystemExit:
        allowed_exit = ['--version', '-h', '--help']
        if not any(x not in sys.argv for x in allowed_exit):
            logger.error('error parsing arguments')
        raise
    except KeyboardInterrupt:
        logger.critical('early exit--keyboard interrupt')
        sys.exit(1)
    except Exception as e:
        exc_type, _, _ = sys.exc_info()
        msg = '{}: {}'.format(exc_type.__name__, str(e))
        logger.exception(msg)
        sys.exit(1)
    else:
        sys.exit(retcode)
