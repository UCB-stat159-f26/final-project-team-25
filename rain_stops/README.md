# **Rain and Berkeley Police Stops**

## ❀ Purpose ❀
The purpose of this project is to determine whether the **Berkeley Police Department makes fewer stops when it rains**, and which kinds of stops disappear. The analysis depends primarily on BPD's RIPA Stop Data from October 2020 through May 2026, with NOAA daily rainfall as supporting data.

## *Main Finding*

Rainy days have about **15 percent fewer stops** than dry days in the same month and on the same weekday, and the drop grows with the amount of rain. Nearly all of the missing stops are **traffic stops**, especially moving violations and stops that would have ended in a citation. Pedestrian stops, stops for a suspected crime, stops made in response to a call, and arrests stay roughly the same.

## *Objectives*

Display a fully reproducible analysis using **Git**, **GitHub**, **R**, **Make**, and **conda**, including project organization, unit tests, documentation, and a pipeline that rebuilds every result from the raw data with a single command.

# ❀ data ❀

Contains the raw BPD stop files and NOAA weather data, along with the processed data created by the cleaning scripts.
> **Note:** *see data/README.md for sources, download settings, and descriptions of every processed file.*

# ❀ R ❀

Contains the shared functions used across the scripts.

**functions.R**
- file paths, constants, and helpers that harmonize the two stop files and clean the weather data

**load_data.R**
- readers that load the processed daily data the same way in every script

**model_helpers.R**
- helpers that fit the Poisson models, compute week-clustered standard errors, and compare kinds of stops

**graph_theme.R**
- shared colors, theme, and save settings for every figure

# ❀ scripts ❀

Contains the pipeline scripts, organized by step.

**cleaning/clean_stops.R**
- cleans and combines the 2020-2023 and 2024-current stop files into one row per stop

**cleaning/clean_weather.R**
- builds daily rainfall from the Berkeley gauges and lines each reading up with the day the rain fell

**build_daily.R**
- turns stops into daily counts, overall and by kind of stop, and attaches the weather

**modeling/models.R**
- estimates the overall rain effect, the timing check, and the effect of light, moderate, and heavy rain

**modeling/model_categories.R**
- estimates the rain effect for each kind of stop and tests whether kinds of stops respond differently

**modeling/model_robustness.R**
- checks the main result against other rain cutoffs, a temperature control, and each stop file separately

**graphing/**
- one script per figure, covering monthly stops and rain, rain intensity, kinds of stops, and the timing check

# ❀ tests ❀

Contains unit tests for the shared functions in R/functions.R.

# ❀ results ❀

Contains the model output tables in csv format.
> **Note:** *percent changes compare rainy days with dry days in the same month and on the same weekday, with 95% confidence intervals clustered by week.*

# ❀ figures ❀

Contains the report figures in PNG format.

# ❀ Makefile ❀

Runs the unit tests and the full pipeline in order, from the raw csv files to every results table and figure. Only reruns the steps affected by a change.

## *Useful Commands*

**make env**
- creates the conda environment from environment.yml

**conda activate rain-stops**
- activates the environment before running anything

**make**
- runs the unit tests and the full pipeline

**make data**
- cleans the raw files and builds the daily tables

**make results**
- fits all models

**make figures**
- draws all figures

**make test**
- runs the unit tests only

**make clean**
- deletes everything the pipeline created, but keeps the raw data

> **Note:** *on a JupyterHub where environments are wiped on restart, build the environment in the home folder with **mamba env create -f environment.yml -p ~/envs/rain-stops** and activate it with **conda activate ~/envs/rain-stops**.*

# ❀ environment.yml ❀

Specifies the conda environment, including R and every package the pipeline uses.

# ❀ .gitignore ❀

Specifies files to not track in git.
> **Note:** *ignores R session files, Jupyter checkpoint folders, and system files.*