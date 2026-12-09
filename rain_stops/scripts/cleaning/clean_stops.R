suppressPackageStartupMessages({
    library(readr)
    library(dplyr)
    library(lubridate)
})

source("R/functions.R")

dir.create("data/processed", showWarnings = FALSE, recursive = TRUE)

read_raw = function(path) {
    read_csv(
        path, col_types = cols(.default = col_character()),
        na = c("", "NA"),
        progress = FALSE)
}

old_raw = read_raw(paths$raw_stops_old)
new_raw = read_raw(paths$raw_stops_new)

old = old_raw %>%
    one_row_per_stop("LEA_RecordID", "PersonNum") %>%
    transmute(
        stop_id = LEA_RecordID, 
        source_file = "2020-2023",
        date = as_date(mdy_hm(DateTimeOfStop)), 
        type = harmonize_type(TypeOfStop), 
        dispatched = harmonize_dispatched(RespToServiceCall),
        reason = classify_reason(TrafficViolationType, BasisOfSuspicion),
        traffic_type = harmonize_traffic_type(TrafficViolationType),
        result = classify_result(ResultOfStop)) %>%
    filter(date < file_split_date)

new = new_raw %>%
    one_row_per_stop("LEA_Record_ID", "PersonNum") %>%
    transmute(
        stop_id = LEA_Record_ID, 
        source_file = "2024-2026",
        date = mdy(StopDate), 
        type = harmonize_type(TypeOfStopDesc), 
        dispatched = harmonize_dispatched(CallForService),
        reason = classify_reason(TrafficViolationType, BasisOfSuspicion, ProbableCause),
        traffic_type = harmonize_traffic_type(TrafficViolationType),
        result = classify_result(ResultOfStop)) %>%
    filter(date >= file_split_date)

stops = bind_rows(old, new) %>%
    arrange(date, stop_id)

stopifnot(
    !anyNA(stops$date),
    !anyDuplicated(stops$stop_id),
    !anyNA(stops$type),
    !anyNA(stops$dispatched),
    all(is.na(stops$traffic_type) == (stops$reason != "Traffic violation"))
)

write_csv(stops, paths$stops_clean)

message(
    "Wrote ", nrow(stops), " stops (",
    nrow(old), " from 2020-2023, ", 
    nrow(new), " from 2024-2026), ",
    min(stops$date), " to ", max(stops$date))
    

