#!/usr/bin/python3

import os
import sys
import streamlit as st
import numpy as np
import pandas as pd
import logging
import io
import zipfile


from utility.orchestrator import execute_command

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s - %(name)s - %(levelname)s - %(message)s",
    datefmt="%Y-%m-%d %H:%M:%S",
)
logger = logging.getLogger(__name__)
logger.setLevel(logging.INFO)

config_file = '/'.join([os.getcwd(),'config.ini'])

# @st.cache_data
def run_orchestrator(**kwargs):
    # print(kwargs)
    pathway_type = ' '.join(kwargs["pathway_type"])
    cmd = f'python3 ./utility/orchestrator.py --config-file {config_file} --pathway-types {pathway_type} '
    cmd += f'--input-file {kwargs["uploaded_file"]} --output-dir ./fig_out'
    # execute_command(cmd)

    output_zip_file = "/".join([os.getcwd(),"data.zip"])
    # zip_buffer = io.BytesIO()
    with zipfile.ZipFile(
        output_zip_file, mode="w", compression=zipfile.ZIP_DEFLATED
        ) as zip_file:
        for pathway in kwargs["pathway_type"]:
            file_name = f'{os.path.basename(kwargs["uploaded_file"])}'.replace('.tsv',f'_{pathway}.pdf')
            pdf_file = '/'.join(['./fig_out',file_name])
            zip_file.write(pdf_file,file_name)

    st.session_state.multiselect = []
    
    st.session_state.data_to_download = True
    return output_zip_file


def run_app():
    retcode = 0

    st.title("Upload Expression tab seperated expression File containing TPM values")
    uploaded_file = st.file_uploader("Choose file:",
                             type=['tsv','csv'],
                             accept_multiple_files=False)
    file_path = None
    if uploaded_file is not None:
        file_path = os.path.join('./uploaded_files/', uploaded_file.name)
        with open(file_path, "wb") as f:
            f.write(uploaded_file.getbuffer())
        st.write("Filename:", uploaded_file.name)

    button_text = ['KEGG', 'REACTOME', 'IMMUNESig']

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

    # if 'data_to_download' not in st.session_state:
    #     st.session_state['data_to_download'] = None

    st.button(
        "Run", on_click=run_orchestrator, kwargs=
        {'pathway_type': list(st.session_state['my_multiselect_key']),
         'uploaded_file': file_path
         }
    )
    
    if st.session_state.Run:
        with open(st.session_state.data_to_download,'rb') as fl:
            st.download_button(
                label="Download Results Zip files for pathways",
                data=fl,
                file_name="data.zip",
                mime="application/zip"
                )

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
