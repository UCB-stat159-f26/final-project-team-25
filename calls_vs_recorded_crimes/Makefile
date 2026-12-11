.PHONY: env data all test clean

# Create the conda environment, or update it if it already exists
env:
	conda env update -n calls-vs-arrests -f environment.yml --prune

# Clean raw data into data/clean/
data: data/clean/linked_arrests_calls.csv
data/clean/linked_arrests_calls.csv: R/01_clean_data.R R/functions.R data/raw/Arrests_Log.csv data/raw/callsforservice_csv.csv
	Rscript R/01_clean_data.R



# Build every graph and table into outputs/
all: data
	Rscript R/02_analysis.R

test:
	Rscript -e 'testthat::test_dir("tests/testthat", stop_on_failure = TRUE)'

clean:
	rm -f data/clean/*.csv outputs/*
