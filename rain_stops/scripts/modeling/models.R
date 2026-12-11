suppressPackageStartupMessages({
    library(readr)
    library(dplyr)
    library(purrr)
})

source("R/functions.R")
source("R/load_data.R")
source("R/model_helpers.R")

dir.create("results", showWarnings = FALSE, recursive = TRUE)

panel = read_panel()

summary_stats = panel %>%
    group_by(period) %>%
    summarise(
        days = n(),
        rainy_days = sum(rainy),
        stops = sum(n_stops),
        mean_stops_dry_day = mean(n_stops[rainy == 0]),
        mean_stops_rainy_day = mean(n_stops[rainy == 1]),
        .groups = "drop") %>%
    bind_rows(
        panel %>%
        summarise(
            period = "All",
            days = n(),
            rainy_days = sum(rainy),
            stops = sum(n_stops),
            mean_stops_dry_day = mean(n_stops[rainy == 0]),
            mean_stops_rainy_day = mean(n_stops[rainy == 1])))

write_csv(summary_stats, "results/summary_stats.csv")

main_model = fit_poisson(panel, "rainy")

main_effect = rain_effects(main_model, panel, "rainy") %>%
    bind_cols(raw_means(panel)) %>%
    mutate(
        days = nrow(panel),
        rainy_days = sum(panel$rainy))

write_csv(main_effect, "results/main_effect.csv")

timing_windows = tibble(
    window = c("Two days before", "Day before", "Same day (main)", "Day after (placebo)"),
    column = c("rain_mm_prev2", "rain_mm_prev", "rain_mm", "rain_mm_next"))

timing_check = pmap_dfr(timing_windows, function(window, column) {
    data = panel %>%
    filter(!is.na(.data[[column]])) %>%
    mutate(rain_window = as.integer(.data[[column]] >= rainy_threshold_mm))
    model = fit_poisson(data, "rain_window")
    rain_effects(model, data, "rain_window") %>%
    mutate(
        window = window,
        days = nrow(data),
        .before = 1)
})

write_csv(timing_check, "results/timing_check.csv")

intensity_model = fit_poisson(panel, c("light", "moderate", "heavy"))

intensity = rain_effects(intensity_model, panel, c("light", "moderate", "heavy")) %>%
    mutate(
        intensity = levels(panel$intensity)[2:4],
        days = as.integer(table(panel$intensity)[2:4]),
        .before = 1)

write_csv(intensity, "results/intensity.csv")

message(
    "Main effect: ", round(main_effect$pct_change, 1), "% stops on rainy days (95% CI ",
    round(main_effect$ci_low, 1), " to ", round(main_effect$ci_high, 1), ")")