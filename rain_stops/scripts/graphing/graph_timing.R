suppressPackageStartupMessages({
    library(readr)
    library(dplyr)
    library(ggplot2)
})

source("R/graph_theme.R")

timing = read_csv("results/timing_check.csv", show_col_types = FALSE) %>%
    mutate(window = factor(window, levels = window))

timing_graph = ggplot(timing, aes(x = window, y = pct_change)) +
    geom_hline(
        yintercept = 0,
        color = col_muted,
        linewidth = 0.4) +
    geom_errorbar(
        aes(ymin = ci_low, ymax = ci_high),
        width = 0.12,
        color = col_series,
        linewidth = 0.6) +
    geom_point(color = col_series, size = 3) +
    scale_y_continuous(labels = function(x) paste0(x, "%")) +
    labs(
        title = "Stops fall on the day it rains, not the day after",
        subtitle = "Change in daily stops when rain (1 mm or more) falls on each day relative to the stop",
        x = "When the rain fell",
        y = "Change in daily stops",
        caption = model_caption) +
    theme_report() +
    theme(panel.grid.major.x = element_blank())

save_fig(timing_graph, "graph_timing.png", width = 7, height = 4.5)