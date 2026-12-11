suppressPackageStartupMessages({
    library(readr)
    library(dplyr)
    library(tidyr)
})

source("R/functions.R")

dir.create("data/processed", showWarnings = FALSE, recursive = TRUE)
dir.create("results", showWarnings = FALSE, recursive = TRUE)

weather_raw = read_csv(
    paths$raw_weather, 
    col_types = cols(.default = col_character()), 
    na = c("", "NA"),
    progress = FALSE) %>%
    mutate(
        DATE = as.Date(DATE), 
        PRCP = as.numeric(PRCP), 
        TMAX = as.numeric(TMAX), 
        TMIN = as.numeric(TMIN))

prcp_wide = weather_raw %>%
    filter(
        !is.na(PRCP), 
        ghcn_quality_flag(PRCP_ATTRIBUTES) == "") %>%
    select(DATE, STATION, PRCP) %>%
    pivot_wider(
        names_from = STATION, 
        values_from = PRCP)

calendar = tibble(DATE = seq(min(weather_raw$DATE), max(weather_raw$DATE), by = "day"))

prcp_wide = calendar %>%
    left_join(prcp_wide, by = "DATE")

rain_station = rep(NA_character_, nrow(prcp_wide))

for (station in rev(intersect(station_priority, names(prcp_wide)))) {
    rain_station = if_else(!is.na(prcp_wide[[station]]), station, rain_station)
}

prcp_daily = prcp_wide %>%
    transmute(
        date = DATE, 
        prcp_recorded = first_available(prcp_wide, station_priority),
        rain_station = rain_station)

temp_daily = weather_raw %>%
    filter(STATION == temperature_station) %>%
    transmute(
        date = DATE, 
        tmax_c = if_else(ghcn_quality_flag(TMAX_ATTRIBUTES) == "", TMAX, NA_real_),
        tmin_c = if_else(ghcn_quality_flag(TMIN_ATTRIBUTES) == "", TMIN, NA_real_))

weather_daily = prcp_daily %>%
    arrange(date) %>%
    mutate(
        rain_mm = lead(prcp_recorded, 1), 
        rain_mm_prev = lag(rain_mm, 1), 
        rain_mm_prev2 = lag(rain_mm, 2), 
        rain_mm_next = lead(rain_mm, 1)) %>%
    left_join(temp_daily, by = "date")

write_csv(weather_daily, paths$daily_weather)

both = prcp_wide %>%
    filter(
        !is.na(US1CAAL0034),
        !is.na(US1CAAL0060))

agreement = tibble(
    station_a = "US1CAAL0034",
    station_b = "US1CAAL0060",
    days_both_reported = nrow(both),
    correlation = cor(both$US1CAAL0034, both$US1CAAL0060),
    same_rainy_day_call = mean(
        (both$US1CAAL0034 >= rainy_threshold_mm) == (both$US1CAAL0060 >= rainy_threshold_mm)))

write_csv(agreement, "results/station_agreement.csv")

message(
    "Wrote ", nrow(weather_daily), " days of weather, ",
    sum(is.na(weather_daily$prcp_recorded)), " days with no rain reading")