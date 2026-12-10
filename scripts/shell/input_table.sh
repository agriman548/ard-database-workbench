#!/bin/bash

## Upload input data (TSV) to a specified table in the database 

source /home/ARO.local/collaboration/michalm_collab/ARD/Projects_DB/envs/database/env_database.sh

python -m scripts.python.input_table \
--table samples \
--file input_staging/project_1_analysis_units_to_add.tsv \ #this only works for the first project???? find a way to fix this
--verbose #--no-commit
