suppressPackageStartupMessages({
    library(readr)
    library(dplyr)
    library(tidyr)
    library(lubridate)
})

source("R/functions.R")

stops = read_csv(
    paths$stops_clean, 
    col_types = cols(date = col_date(), 
                     .default = col_character()),
    progress = FALSE)

weather = read_csv(
    paths$daily_weather, 
    col_types = cols(date = col_date(), 
                     rain_station = col_character(),
                     .default = col_double()),
    progress = FALSE)

study_days = tibble(date = seq(min(stops$date), max(stops$date), by = "day"))

daily_panel = study_days %>%
    left_join(count(stops, date, name = "n_stops"), by = "date") %>%
    mutate(n_stops = coalesce(n_stops, 0L)) %>%
    left_join(weather, by = "date") %>%
    mutate(
        rainy = as.integer(rain_mm >= rainy_threshold_mm), 
        intensity = rain_intensity(rain_mm),
        day_of_week = as.character(wday(date, label = TRUE, 
                                        abbr = TRUE, week_start = 1)),
        year_month = format(date, "%Y-%m"), 
        week = floor_date(date, unit = "week", week_start = 1), 
        period = if_else(date < file_split_date, "2020-2023", "2024-2026"))

stopifnot(
    !anyNA(daily_panel$rain_mm),
    !anyNA(daily_panel$rain_mm_next), 
    sum(daily_panel$n_stops) == nrow(stops))

write_csv(daily_panel, paths$daily_panel)

daily_counts = stops %>%
    mutate(
        type_by_dispatch = paste(
            type, 
            if_else(dispatched == "Self-initiated", "self initiaited", "dispatched"), 
            sep = ", ")) %>%
    select(date, type, reason, dispatched,
           traffic_type, result, type_by_dispatch) %>%
    pivot_longer(
        -date, 
        names_to = "dimension", 
        values_to = "category") %>%
    filter(!is.na(category)) %>%
    count(dimension, category, date, name = "n_stops") %>%
    complete(
        nesting(dimension, category), 
        date = study_days$date, 
        fill = list(n_stops = 0L)) %>%
    arrange(dimension, category, date)

write_csv(daily_counts, paths$daily_counts)

message(
    "Wrote ", nrow(daily_panel), " days (", 
    sum(daily_panel$rainy), " rainy) and ", 
    n_distinct(paste(daily_counts$dimension, 
                     daily_counts$category)), 
    " stop categories")