# Makes the tables and graphs in outputs/. Run after 01_clean_data.R.
library(ggplot2)
source("R/functions.R")
dir.create("outputs", showWarnings = FALSE)

linked <- read.csv("data/clean/linked_arrests_calls.csv")
linked$gap_group <- gap_group(linked$gap_minutes)
cats <- c("robbery", "burglary", "theft_fraud", "violence_weapons", "drugs",
          "traffic_dui", "disorder_property", "warrant_court", "other")
