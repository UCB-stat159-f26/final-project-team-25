# Reads raw data, links arrests to calls and writes the clean dataset.
# Run from the project root: Rscript R/01_clean_data.R
source("R/functions.R")
library(tidyverse)
arrests <- clean_arrests(read.csv("data/raw/arrests_log.csv", fileEncoding = "UTF-8-BOM"))
calls <- read.csv("data/raw/callsforservice_csv.csv", fileEncoding = "UTF-8-BOM")

linked <- link_arrests_to_calls(arrests, calls)
# Every arrest should find its call; stop loudly if that assumption breaks.
# A few calls have a blank timestamp in the source, so their time gap stays missing.
stopifnot(!anyNA(linked$Call_Type))
cat(sum(is.na(linked$gap_minutes)), "arrest(s) with a missing call time\n")

linked$arrest_time <- format(linked$arrest_time, "%Y-%m-%d %H:%M:%S", tz = "UTC")
linked$call_time <- format(linked$call_time, "%Y-%m-%d %H:%M:%S", tz = "UTC")
write.csv(linked, "data/clean/linked_arrests_calls.csv", row.names = FALSE)
cat("Linked", nrow(linked), "arrests to calls\n")
