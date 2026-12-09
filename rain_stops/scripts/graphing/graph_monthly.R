suppressPackageStartupMessages({
    library(dplyr)
    library(tidyr)
    library(lubridate)
    library(ggplot2)
})

source("R/functions.R")
source("R/load_data.R")
source("R/graph_theme.R")

panel = read_panel()

monthly = panel %>%
    mutate(month = floor_date(date, "month")) %>%
    group_by(month) %>%
    summarize(
        `Police stops per day` = mean(n_stops),
        `Rain (mm per month)` = sum(rain_mm),
        .groups = "drop") %>%
    pivot_longer(
        -month,
        names_to = "measure",
        values_to = "value")

monthly_graph = ggplot(monthly, aes(x = month, y = value)) +
    geom_col(
        data = filter(monthly, measure == "Rain (mm per month)"),
        fill = col_series,
        width = 25) +
    geom_line(
        data = filter(monthly, measure == "Police stops per day"),
        color = col_series,
        linewidth = 0.7) +
    facet_wrap(
        ~measure,
        ncol = 1,
        scales = "free_y") +
    scale_x_date(
        date_breaks = "6 months",
        date_labels = "%b %Y") +
    labs(
        title = "Stops and rain by month, Oct 2020 to May 2026",
        subtitle = "Berkeley's rain comes in winter storms, so the analysis compares rainy and dry days within the same month",
        x = NULL,
        y = NULL) +
    theme_report()

save_fig(monthly_graph, "graph_monthly_context.png", width = 8, height = 5)