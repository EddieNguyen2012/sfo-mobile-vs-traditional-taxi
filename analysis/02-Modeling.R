library(tidyverse)
library(ggplot2)
filtered_df <- read.csv('data/filtered_data.csv')

filtered_df$order_type <- relevel(factor(filtered_df$order_type), ref = "In person")

model <- lm(data = filtered_df, log(total_fare_amount) ~ order_type + log(distance) + duration + time_of_day)
summary(model)

plot(model)


# Model with distance and booking type interaction
alt_model <- lm(data = filtered_df, log(total_fare_amount) ~ order_type * log(distance) + duration + time_of_day)
summary(alt_model)

plot(model)