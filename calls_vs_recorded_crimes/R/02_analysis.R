# Makes the tables and graphs in outputs/. Run after 01_clean_data.R.
library(ggplot2)
source("R/functions.R")
dir.create("outputs", showWarnings = FALSE)

linked <- read.csv("data/clean/linked_arrests_calls.csv")
linked$gap_group <- gap_group(linked$gap_minutes)
categories <- c("robbery", "burglary", "theft_fraud", "violence_weapons", "drugs",
          "traffic_dui", "disorder_property", "warrant_court", "other")

# 1. Which charges follow each call type? Only offense-specific calls are shown.
# Let's make sure the call_category is not "not offense-specific" before we create the pairs data frame.
offense <- linked[linked$call_category != "not offense-specific", ]
pairs <- do.call(rbind, lapply(seq_len(nrow(offense)), function(i)
  data.frame(call_category = offense$call_category[i],
             charge = strsplit(offense$charge_categories[i], "\\|")[[1]])))
# A heatmap of call categories vs charge categories, showing the number of arrests for each combination.
# This can help us see which call types are most likely to lead to which charges. 
# For example, we might expect that calls categorized as "robbery" would often lead to charges in the "robbery" category, while calls categorized as "disorder_property" might lead to charges in the "disorder_property" category.
heat <- as.data.frame(table(call_category = pairs$call_category, charge = pairs$charge))
heat$charge <- factor(heat$charge, levels = cats)
p1 <- ggplot(heat, aes(charge, call_category, fill = Freq)) +
  geom_tile(colour = "white") + geom_text(aes(label = Freq)) +
  scale_fill_gradient(low = "grey95", high = "steelblue") +
  labs(x = "Charge category", y = "Call category", fill = "Arrests") +
  theme(axis.text.x = element_text(angle = 30, hjust = 1))
ggsave("outputs/call_vs_charge_heatmap.png", p1, width = 8, height = 4)
#This distribution can inform us about the relationship between the nature of the call and the resulting charges.
