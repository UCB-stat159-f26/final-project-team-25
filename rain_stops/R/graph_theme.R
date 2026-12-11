suppressPackageStartupMessages({
    library(ggplot2)
})

col_series = "steelblue"
col_text = "black"
col_muted = "gray40"
col_grid = "lightgray"

model_caption = "Poisson regression with day-of-week and month fixed effects. Bars are 95% CIs, standard errors clustered by week."

theme_report = function() {
    theme_minimal(base_size = 11) +
    theme(
        text = element_text(color = col_text),
        axis.text = element_text(color = col_muted),
        axis.title = element_text(color = col_muted),
        plot.title = element_text(face = "bold", size = 12),
        plot.subtitle = element_text(color = col_muted),
        plot.caption = element_text(color = col_muted, hjust = 0),
        panel.grid.minor = element_blank(),
        panel.grid.major = element_line(color = col_grid, linewidth = 0.3),
        strip.text = element_text(face = "bold", color = col_text, hjust = 0),
        plot.background = element_rect(fill = "white", color = NA))
}

save_fig = function(plot, file, width, height) {
    dir.create("figures", showWarnings = FALSE, recursive = TRUE)
    ggsave(
        file.path("figures", file),
        plot,
        width = width,
        height = height,
        dpi = 300,
        bg = "white")
}