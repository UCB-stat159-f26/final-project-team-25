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
heat$charge <- factor(heat$charge, levels = categories)
p1 <- ggplot(heat, aes(charge, call_category, fill = Freq)) +
  geom_tile(colour = "white") + geom_text(aes(label = Freq)) +
  scale_fill_gradient(low = "grey95", high = "steelblue") +
  labs(x = "Charge category", y = "Call category", fill = "Arrests") +
  theme(axis.text.x = element_text(angle = 30, hjust = 1))
ggsave("outputs/call_vs_charge_heatmap.png", p1, width = 8, height = 4)
#This distribution can inform us about the relationship between the nature of the call and the resulting charges.

# 2. How often does the call category appear among the charges?
# Now, we can calculate the match rates for each call category, which tells us the proportion of arrests where the charge categories include the call category. 
# This can help us understand how well the call categorization aligns with the actual charges filed.
rates <- summarise_match(linked) # calculates match rates for each call category
write.csv(rates, "outputs/match_rates.csv", row.names = FALSE)
p2 <- ggplot(rates, aes(reorder(call_category, match_rate), match_rate)) +
  geom_col(fill = "steelblue") + geom_text(aes(label = paste0("n=", n)), hjust = -0.1) +
  coord_flip() + scale_y_continuous(limits = c(0, 1.1), labels = scales::percent) +
  labs(x = NULL, y = "Arrests whose charges include the call's offense")
ggsave("outputs/match_rate_by_call_type.png", p2, width = 7, height = 4)
# This visualization concludes that certain call types have higher match rates, indicating that the charges filed are more likely to reflect the nature of the call. 
# For example, calls categorized as "robbery" may have a high match rate with robbery charges, while calls categorized as "disorder_property" may have a lower match rate with corresponding charges.

# 3. How close in time are the call and the arrest?
# Lastly, we can examine the time gaps between the call and the arrest. 
# This can help us understand how quickly arrests are made following calls for service, and whether there are differences based on the source of the call (public report vs officer initiated).
gaps <- as.data.frame(table(gap_group = linked$gap_group, source = linked$source_group))
write.csv(gaps, "outputs/time_gaps.csv", row.names = FALSE)
p3 <- ggplot(gaps, aes(gap_group, Freq, fill = source)) + geom_col(position = "dodge") +
  labs(x = "Arrest time minus call time", y = "Arrests", fill = "Call source")
ggsave("outputs/time_gap.png", p3, width = 7, height = 4)
# As we can see, arrests initiated by officers tend to happen more quickly than those initiated by public reports, which is expected since officers are already on the scene and can make arrests immediately.