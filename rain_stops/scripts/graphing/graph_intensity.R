suppressPackageStartupMessages({
    library(readr)
    library(dplyr)
    library(ggplot2)
    library(scales)
})
source("R/functions.R")
source("R/load_data.R")
source("R/graph_theme.R")

panel = read_panel()

intensity = read_csv("results/intensity.csv", show_col_types = FALSE)

plot_data = bind_rows(
    tibble(
        intensity = levels(rain_intensity(0))[1],
        pct_change = 0,
        ci_low = NA_real_,
        ci_high = NA_real_,
        days = sum(panel$intensity == levels(rain_intensity(0))[1])), 
    intensity %>%
    select(intensity, pct_change, ci_low, ci_high, days)) %>%
    mutate(
        label = paste0(intensity, "\n", comma(days), " days"),
        label = factor(label, levels = label))

intensity_graph = ggplot(plot_data, aes(x = label, y = pct_change)) +
    geom_hline(
        yintercept = 0,
        color = col_muted,
        linewidth = 0.4) +
    geom_errorbar(
        aes(ymin = ci_low, ymax = ci_high),
        width = 0.12,
        color = col_series,
        linewidth = 0.6,
        na.rm = TRUE) +
    geom_point(color = col_series, size = 3) +
    scale_y_continuous(labels = function(x) paste0(x, "%")) +
    labs(
        title = "The heavier the rain, the fewer the stops",
        subtitle = "Change in daily police stops compared with dry days in the same month",
        x = NULL,
        y = "Change in daily stops",
        caption = model_caption) +
    theme_report() +
    theme(panel.grid.major.x = element_blank())

save_fig(intensity_graph, "graph_intensity.png", width = 7, height = 4.5)