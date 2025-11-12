#!/usr/bin/python3

import os
import sys
import streamlit as st
import numpy as np
import logging
from utility.orchestrator import trigger_run

logger = logging.getLogger('my_app_logger')
logger.setLevel(logging.DEBUG)


def clear_multi(*args):
    trigger_run(args)
    st.session_state.multiselect = []
    return


def run_app():
    retcode = 0

    st.title("Upload Expression tab seperated expression File containing TPM values")
    files = st.file_uploader("Choose file:",
                             type=['tsv','csv'],
                             accept_multiple_files=False)
    
    button_text = ['KEGG', 'REACTOME', 'MSig', 'IMMUNESig']

    if "all_option" not in st.session_state:
        st.session_state.all_option = True
        st.session_state.selected_options = button_text

    def multi_change():
    # this runs BEFORE the rest of the script when a change is detected
    # from your selectbox to set checkbox
        if len(st.session_state.selected_options) == 4:
            st.session_state.all_option = True
        else:
            st.session_state.all_option = False
        return
    
    
    st.markdown("""
    <style>
        .stMultiSelect > label {
            font-size: 150%; 
            font-weight: bold;
            color: blue;
        } 
    </style>
    """, unsafe_allow_html=True)
    selected_btn = st.multiselect('Select Pathways:', button_text, 
                                  default=list(button_text), 
                                  on_change=multi_change,  
                                  key='my_multiselect_key')

    st.button("Run", on_click=clear_multi, args=list(st.session_state['my_multiselect_key']))


    return retcode


if __name__ == '__main__':
    # """ USAGE: streamlit run app.py """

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
