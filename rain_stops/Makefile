# `make` runs the tests, then everything from the raw CSVs to the results and figures.
# Run `make env` once, then `conda activate rain-stops` before `make`.

RSCRIPT = Rscript
ENV_NAME = rain-stops
FUNCTIONS = R/functions.R
MODEL_HELPERS = R/functions.R R/load_data.R R/model_helpers.R

STOPS = data/processed/stops_clean.csv
WEATHER = data/processed/daily_weather.csv
PANEL = data/processed/daily_panel.csv
COUNTS = data/processed/daily_counts_by_category.csv

MAIN = results/main_effect.csv
MAIN_ALL = $(MAIN) results/summary_stats.csv results/timing_check.csv results/intensity.csv
CATEGORIES = results/by_category.csv
CATEGORIES_ALL = $(CATEGORIES) results/category_differences.csv
ROBUSTNESS = results/robustness.csv
RESULTS = $(MAIN_ALL) $(CATEGORIES_ALL) $(ROBUSTNESS)

FIGURES = figures/graph_monthly_context.png figures/graph_intensity.png figures/graph_by_category.png figures/graph_timing.png

.PHONY: all env data results figures test clean

all: test results figures

# env: create (or update) the conda environment
env:
	conda env create -f environment.yml || conda env update -n $(ENV_NAME) -f environment.yml --prune

# data: clean the raw files and build the daily tables
data: $(PANEL) $(COUNTS)

# results: fit the models
results: $(RESULTS)

# figures: draw the report figures
figures: $(FIGURES)

# test: tests for the helper functions
test:
	$(RSCRIPT) -e 'testthat::test_dir("tests", stop_on_failure = TRUE)'

# ---- Cleaning ---- 

$(STOPS): scripts/cleaning/clean_stops.R $(FUNCTIONS) data/raw/stops_2020_2023.csv data/raw/stops_2024_current.csv
	$(RSCRIPT) $<

$(WEATHER): scripts/cleaning/clean_weather.R $(FUNCTIONS) data/raw/noaa_ghcnd_berkeley.csv
	$(RSCRIPT) $<
results/station_agreement.csv: $(WEATHER) ;

$(PANEL): scripts/build_daily.R $(FUNCTIONS) $(STOPS) $(WEATHER)
	$(RSCRIPT) $<
$(COUNTS): $(PANEL) ;

# ---- Models ----
$(MAIN): scripts/modeling/models.R $(MODEL_HELPERS) $(PANEL)
	$(RSCRIPT) $<
$(filter-out $(MAIN),$(MAIN_ALL)): $(MAIN) ;

$(CATEGORIES): scripts/modeling/model_categories.R $(MODEL_HELPERS) $(PANEL) $(COUNTS)
	$(RSCRIPT) $<
$(filter-out $(CATEGORIES),$(CATEGORIES_ALL)): $(CATEGORIES) ;

$(ROBUSTNESS): scripts/modeling/model_robustness.R $(MODEL_HELPERS) $(PANEL)
	$(RSCRIPT) $<

# ---- Figures ----

figures/graph_monthly_context.png: scripts/graphing/graph_monthly.R R/graph_theme.R $(FUNCTIONS) R/load_data.R $(PANEL)
	$(RSCRIPT) $<

figures/graph_intensity.png: scripts/graphing/graph_intensity.R R/graph_theme.R $(FUNCTIONS) R/load_data.R $(PANEL) results/intensity.csv
	$(RSCRIPT) $<

figures/graph_by_category.png: scripts/graphing/graph_categories.R R/graph_theme.R results/by_category.csv
	$(RSCRIPT) $<

figures/graph_timing.png: scripts/graphing/graph_timing.R R/graph_theme.R results/timing_check.csv
	$(RSCRIPT) $<

# clean: delete everything the pipeline made, but it keeps data/raw
clean:
	rm -f data/processed/*.csv results/*.csv figures/*.png