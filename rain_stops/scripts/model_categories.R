suppressPackageStartupMessages({
    library(readr)
    library(dplyr)
})

source("R/functions.R")
source("R/load_data.R")
source("R/model_helpers.R")

dir.create("results", showWarnings = FALSE, recursive = TRUE)

panel = read_panel()
category_data = read_category_data(panel)

by_category = category_data %>%
    group_by(dimension, category) %>%
    group_modify(function(data, key) {
        model = fit_poisson(data, "rainy")
        rain_effects(model, data, "rainy") %>%
        bind_cols(raw_means(data)) %>%
        mutate(total_stops = sum(data$n_stops), .before = 1)}) %>%
    ungroup() %>%
    select(-term)

write_csv(by_category, "results/by_category.csv")

category_differences = bind_rows(
    compare_categories(category_data, "type", "Pedestrian", "Vehicle"),
    compare_categories(category_data, "reason", "Suspected crime", "Traffic violation"),
    compare_categories(category_data, "dispatched", "Dispatched (call for service)", "Self-initiated"))

write_csv(category_differences, "results/category_differences.csv")

message("Wrote rain effects for ", nrow(by_category), " kinds of stops")