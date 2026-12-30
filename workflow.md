# Workflow Guide

This guide describes the workflow for adding a new project, entering its data into the database, preparing and running the analysis pipeline, and exporting the results as TSV files. The work uses DB Browser, shell scripts, and Excel files.

The bash scripts usually contain the parameters and call the relevant Python script. Edit the parameters in the bash script before running it; you normally do not need to enter them in the command line.

## Step 1: Set up the environment

Start by installing a tool for viewing and editing the SQLite database. DB Browser for SQLite is the main tool I used for this project. Another option is DBeaver.

If the `.db` file is located on a server and you are using Windows, consider using SSHFS to mount the server in the file explorer. This allows you to access the server's files locally.

The project also includes a `config.yml` file with the usual environment settings. It normally does not need to be changed.

Conda Environments:

Before starting, make sure the required Conda environments exist. The environment definition files are located in the main directory:

database_environment.yml
sqlitebrowser_environment.yml

Check whether the environments already exist:
conda env list

If they are missing, create them using:
conda env create -f database_environment.yml
conda env create -f sqlitebrowser_environment.yml

the environments should be located in the envs/ directory.

## Step 2: Choose the project

Pick the article you want to work on. If some information about the article is already in the database, fill in any missing information. If it is new, create the project record first.

## Step 3: Manually add general project data

Add the core project data to the database. This includes the tables:

- projects
- amplicon_types
- project_amplicon_types
- sequencing_runs
- analysis_datasets
- treatments
- locations
- rootstocks
- sampling_compartments

If relevant, treatment elements and treatment element assignments should also be added.

## Step 4: Add raw FASTQ files

Place the raw sequencing files into a project specific directory which should be located in the raw_reads_projects directory
For example
- raw_reads_projects/project1
- raw_reads_projects/2

Later scripts will look for the raw files in here, so make sure they are place correctly.

## Step 5: Open the GUI and inspect the project

Open the GUI and review the project before adding more data. The GUI can help review the current state of your project as well as any other project present on the database.
The GUI is also a useful tool for exporting any project specific data into TSV files and downloading template TSV files for the import workflow
The GUI can be launched at any time from the designated shell script in the project.

- scripts/shell/run_gui_main.sh

## Step 6: Add samples

Use the import workflow to add rows to the database:

1. Open the add samples interface in the GUI
2. Choose the number of samples to add
3. Download the TSV template
4. Fill in the TSV in Excel or another spreadsheet tool
5. Save the file under 'input_staging/'
6. Edit the input_table script to match the table and file you just saved
7. Run the input_table script 

Scripts for this step:

- scripts/shell/input_table.sh

A useful note is to close DB Browser before using the import script so that the database is not accidentally overwritten by another process.

## Step 7: Add sequencing outputs

1. Open the add sequencing outputs interface in the GUI
2. Choose the number of sequencing outputs to add
3. Download the TSV template
4. Fill in the TSV in Excel or another spreadsheet tool
5. Save the file under 'input_staging/'
6. Edit the input_table script to match the table and file you just saved
7. Run the input_table script 

- scripts/shell/input_table.sh
  
If the raw files are from NCBI (you have SRR accessions), download the Runs metadata table from the SRA Run Selector, convert to TSV, place it in input_staging/, and import into ref_SRA_run_info with the script listed above. This will help with getting information and labels from NCBI.

The data should be prepared carefully because these records connect raw files to the correct sample, project, and sequencing run.

## Step 8: Add libraries

For libraries, choose which amplicon types were used for each sample. Then download the TSV template and import the records using the same general process.

This step is important because libraries connect the sample to the sequencing target.

Scripts for this step:

- scripts/shell/input_table.sh

## Step 9: Add analysis units and datasets

Repeat the process for analysis units, usually with the sequencing run information included for each library. In many cases, analysis units can be associated with datasets automatically after they are added to the database.

Scripts for this step:

- scripts/shell/dataset_base_write_inputs.sh

This is used to assign datasets automatically after the relevant rows are inserted.

## Step 10: Double check names and labels

To ensure the pipeline works as smoothly as possible, double check if any important names or labels are not set and update them accordingly with these 2 scripts
Don't forget to make sure the scripts have been edited to match the correct Project ID
- scripts/shell/update_null_au_names.sh
- scripts/shell/refresh_all_labels.sh

## Step 11: Prepare the pipeline folder

To make the pipeline folder, adjust the parameters in the pipeline input script and run it.

The first step of the pipeline sometimes includes gzipping FASTQ files, which can be resource intensive. In some setups, this part may need to be run from the main directory using multiple hpc CPUs.

- scripts/shell/database_to_pipeline_input.sh
or
- hpc database_to_pipeline_input.sh

pipelines will saved in the \[pipeline_runs/] directory:

## Step 12: Run the analysis workflow

After the pipeline folder has been prepared, the analysis can begin. Typical steps include:

- Run FastQC and MultiQC with the \[run_all_qc.sh] script on the raw files
- Use the workflow script for the desired pipeline, such as the Qiime workflow file
- Adjust the workflow script according to the amplicon type and QC settings
- Run the pipeline on the HPC system

In this project, the pipeline work is strongly tied to the generated folder structure and the input files produced by the database export scripts.

Make sure to update the pipeline run info in the database with the \[update_pipeline_run_from_snakemake.sh] script.

- scripts/shell/update_pipeline_run_from_snakemake.sh

## Step 13: Export results

After analysis, export the results into simple, readable data formats. Common export steps include:

- scripts/shell/qiime_export_needed.sh
- scripts/shell/biom_export_needed.sh

These exports make the results easier to inspect, compare, and share.

## Step 14: Upload results to the database

Use this step only if you want to save the pipeline results to the SQLite database. It is not required for the main workflow.

Scripts for this step:

- scripts/shell/upload_pipeline_run_results_to_database.sh

This uploads the ASV FASTA, feature counts, and taxonomy files to the database and links them to the pipeline run.

The database file will become significantly larger after this step.

## Step 15: Export selected samples

Use this step when you want count, metadata, and taxonomy tables for selected samples.

1. Edit the SQL queries in `export_tables.py` to select the samples and data you need.
2. Runs script for this step:

- scripts/shell/export_tables.sh

The exported tables will be written to `exported_results/`.

## Practical advice

- Use the GUI and DB browser for inspection and manual review
- Use the scripts for batch import and repeated processing tasks
- Keep names, labels, and file paths consistent to reduce confusion
- Check that samples, libraries, sequencing outputs, and analysis units are linked correctly before running analysis

With a consistent workflow, the project becomes much easier to maintain and much easier to understand over time.
