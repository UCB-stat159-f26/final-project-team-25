suppressPackageStartupMessages({
    library(readr)
    library(dplyr)
})

read_panel = function(path = paths$daily_panel) {
    read_csv(
        path, 
        col_types = cols(
            date = col_date(), 
            week = col_date(), 
            rain_station = col_character(), 
            intensity = col_character(), 
            day_of_week = col_character(), 
            year_month = col_character(), 
            period = col_character(), 
            .default = col_double()),
        progress = FALSE) %>%
    mutate(
        intensity = factor(intensity, levels = levels(rain_intensity(0))), 
        light = as.integer(intensity == levels(intensity)[2]), 
        moderate = as.integer(intensity == levels(intensity)[3]),
        heavy = as.integer(intensity == levels(intensity)[4]),
        rainy_2020_2023 = rainy * (period == "2020-2023"), 
        rainy_2024_2026 = rainy * (period == "2024-2026"))
}

read_daily_counts = function(path = paths$daily_counts) {
    read_csv(
        path, 
        col_types = cols(
            date = col_date(), 
            n_stops = col_integer(), 
            .default = col_character()),
        progress = FALSE)
}

read_category_data = function(panel) {
    read_daily_counts() %>%
    left_join(
        panel %>%
        select(date, rainy, day_of_week, year_month, week), by = "date")
}