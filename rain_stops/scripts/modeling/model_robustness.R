suppressPackageStartupMessages({
    library(readr)
    library(dplyr)
    library(sandwich)
})
source("R/functions.R")
source("R/load_data.R")
source("R/model_helpers.R")

dir.create("results", showWarnings = FALSE, recursive = TRUE)

panel = read_panel()

robust_any_rain = panel %>%
    mutate(rain_def = as.integer(rain_mm > 0))
    robust_5mm = panel %>%
    mutate(rain_def = as.integer(rain_mm >= 5))
    temp_days = panel %>%
    filter(!is.na(tmax_c))

period_model = fit_poisson(panel, c("rainy_2020_2023", "rainy_2024_2026"))
period_effects = rain_effects(period_model, panel, c("rainy_2020_2023", "rainy_2024_2026"))

vc_period = vcovCL(period_model, cluster = panel$week)
diff_est = coef(period_model)[["rainy_2024_2026"]] - coef(period_model)[["rainy_2020_2023"]]
diff_se = sqrt(
    vc_period["rainy_2024_2026", "rainy_2024_2026"] + 
    vc_period["rainy_2020_2023", "rainy_2020_2023"] -
    2 * vc_period["rainy_2024_2026", "rainy_2020_2023"])

robustness = bind_rows(
    rain_effects(fit_poisson(panel, "rainy"), panel, "rainy") %>%
    mutate(
        check = "Main: rain of 1 mm or more", days = nrow(panel)),
        rain_effects(fit_poisson(robust_any_rain, "rain_def"), 
                     robust_any_rain, "rain_def") %>%
    mutate(
        check = "Any measurable rain (over 0 mm)", 
        days = nrow(panel)),
        rain_effects(fit_poisson(robust_5mm, "rain_def"), robust_5mm, "rain_def") %>%
    mutate(
        check = "Rain of 5 mm or more", 
        days = nrow(panel)), rain_effects(fit_poisson(temp_days, "rainy"), temp_days, "rainy") %>%
    mutate(
        check = "Days with temperature data, no temperature control", 
           days = nrow(temp_days)), rain_effects(fit_poisson(temp_days, c("rainy", "tmax_c")), temp_days, "rainy") %>%
    mutate(
        check = "Days with temperature data, controlling for high temperature", 
           days = nrow(temp_days)), period_effects %>%
    mutate(
        check = if_else(
            term == "rainy_2020_2023",
            "Older stop file only (2020-2023)",
            "Newer stop file only (2024-2026)"),
        days = if_else(
            term == "rainy_2020_2023",
            sum(panel$period == "2020-2023"),
            sum(panel$period == "2024-2026"))),
    pct_change(diff_est, diff_se) %>%
    mutate(
        term = "rainy_2024_2026 - rainy_2020_2023",
        check = "Difference between files (newer relative to older)",
        days = nrow(panel))) %>%
    select(check, days, pct_change, ci_low, ci_high, p_value)

write_csv(robustness, "results/robustness.csv")

message("Wrote ", nrow(robustness), " robustness checks")