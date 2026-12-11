suppressPackageStartupMessages({
    library(dplyr)
    library(stringr)
})

paths = list(
    raw_stops_old = "data/raw/stops_2020_2023.csv",
    raw_stops_new = "data/raw/stops_2024_current.csv",
    raw_weather = "data/raw/noaa_ghcnd_berkeley.csv",
    stops_clean = "data/processed/stops_clean.csv",
    daily_weather = "data/processed/daily_weather.csv",
    daily_panel = "data/processed/daily_panel.csv",
    daily_counts = "data/processed/daily_counts_by_category.csv")

file_split_date = as.Date("2024-01-01") 

station_priority = c(
    "US1CAAL0034",
    "US1CAAL0060",
    "USC00040693")

temperature_station = "USC00040693"
rainy_threshold_mm = 1

harmonize_type = function(x) {
    x = str_to_lower(str_trim(x))
    case_when(
        str_starts(x, "vehic") ~ "Vehicle",
        str_starts(x, "ped") ~ "Pedestrian",
        str_starts(x, "bic") ~ "Bicycle",
        TRUE ~ NA_character_)
}

harmonize_dispatched = function(x) {
    x = str_to_upper(str_trim(x))
    case_when(
        x %in% c("YES", "Y") ~ "Dispatched (call for service)",
        x %in% c("NO", "N") ~ "Self-initiated",
        TRUE ~ NA_character_)
}

classify_reason = function(traffic_violation_type, basis_of_suspicion, probable_cause = NA_character_) {
    case_when(
        !is.na(traffic_violation_type) ~ "Traffic violation",
        !is.na(basis_of_suspicion) | !is.na(probable_cause) ~ "Suspected crime",
        TRUE ~ "Other (warrant, probation, consent, truancy)")
}

harmonize_traffic_type = function(x) {
    case_when(
        x == "Moving violation" ~ "Moving",
        x == "Equipment violation" ~ "Equipment",
        x == "Non-moving violation including registration" ~ "Non-moving or registration",
        TRUE ~ NA_character_)
}

classify_result = function(x) {
      x = str_to_lower(coalesce(x, ""))
      case_when(
        str_detect(x, "arrest") | str_detect(x, "cite and release") ~ "Arrest or cite and release",
        str_detect(x, "citation") ~ "Citation",
        str_detect(x, "warning") ~ "Warning",
        TRUE ~ "No action or other")
}

one_row_per_stop = function(df, id_col, person_col) {
    ordering = order(
        df[[id_col]],
        as.integer(df[[person_col]]))
    df = df[ordering, ]
    df[!duplicated(df[[id_col]]), ]
}

ghcn_quality_flag = function(attributes) {
    attributes = coalesce(attributes, "")
    flag = str_split_fixed(attributes, ",", 4)[, 2]
    str_trim(flag)
}

first_available = function(values, priority) {
    priority = intersect(priority, names(values))
    out = rep(NA_real_, nrow(values))
    for (station in priority) { out = coalesce(out, values[[station]]) }
    out 
}

rain_intensity = function(rain_mm) {
    cut(
        rain_mm,
        breaks = c(-Inf, 0, 2.5, 10, Inf),
        labels = c("Dry (0 mm)", "Light (up to 2.5 mm)", 
                   "Moderate (2.5 to 10 mm)", "Heavy (over 10 mm)"),
        right = TRUE)
}

pct_change = function(estimate, std_error, level = 0.95) {
    z = qnorm(1 - (1 - level) / 2)
    tibble(
        pct_change = 100 * (exp(estimate) - 1),
        ci_low = 100 * (exp(estimate - z * std_error) - 1),
        ci_high = 100 * (exp(estimate + z * std_error) - 1),
        p_value = 2 * pnorm(-abs(estimate / std_error)))
}

