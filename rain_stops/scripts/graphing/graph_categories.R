suppressPackageStartupMessages({
    library(readr)
    library(dplyr)
    library(ggplot2)
    library(scales)
})

source("R/graph_theme.R")

dimension_labels = c(
    type = "Stop type",
    reason = "Reason for stop",
    traffic_type = "Traffic violation type",
    dispatched = "How the stop started",
    type_by_dispatch = "Type by how it started",
    result = "Most serious result")

by_category = read_csv("results/by_category.csv", show_col_types = FALSE) %>%
    mutate(
        dimension = factor(dimension_labels[dimension], levels = dimension_labels),
        label = paste0(category, " (n = ", comma(total_stops), ")")) %>%
    arrange(dimension, desc(pct_change)) %>%
    mutate(label = factor(label, levels = rev(unique(label))))

categories_graph = ggplot(by_category, aes(x = pct_change, y = label)) +
    geom_vline(
        xintercept = 0,
        color = col_muted,
        linewidth = 0.4) +
    geom_errorbar(
        aes(xmin = ci_low, xmax = ci_high),
        orientation = "y",
        width = 0.2,
        color = col_series,
        linewidth = 0.6) +
    geom_point(color = col_series, size = 2.6) +
    facet_grid(
        dimension ~ .,
        scales = "free_y",
        space = "free_y",
        switch = "y") +
    scale_x_continuous(labels = function(x) paste0(x, "%")) +
    labs(
        title = "Rain removes traffic stops, not pedestrian or crime stops",
        subtitle = "Change in daily stops of each kind on rainy days (1 mm or more) vs dry days",
        x = "Change in daily stops on rainy days",
        y = NULL,
        caption = model_caption) +
    theme_report() +
    theme(
        strip.placement = "outside",
        strip.text.y.left = element_text(angle = 0, hjust = 1, vjust = 1),
        panel.grid.major.y = element_blank(),
        panel.spacing.y = unit(0.8, "lines"))

save_fig(categories_graph, "graph_by_category.png", width = 9, height = 8)