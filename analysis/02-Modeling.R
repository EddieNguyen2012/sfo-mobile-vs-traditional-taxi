library(tidyverse)
library(ggplot2)
filtered_df <- read.csv('data/filtered_data.csv')

filtered_df$order_type <- relevel(factor(filtered_df$order_type), ref = "In person")

model <- lm(data = filtered_df, log(total_fare_amount) ~ order_type + log(distance) + duration + time_of_day)
summary(model)

ggplot(filtered_df, aes(sample = residuals(model))) +
  geom_qq_line() + 
  geom_qq() + 
  xlab("Theoretical quantile (Normal distribution)") +
  ylab("Sample quantile") + 
  ggtitle("Quantile-quantile plot of residuals") +

plot(log(filtered_df$total_fare_amount), resid(model),
     xlab="log(fare amount)",
     ylab="Residual",
     main = "Residual vs. fitted value plot"
     )
abline(0,0)


# Model with distance and booking type interaction
alt_model <- lm(data = filtered_df, log(total_fare_amount) ~ order_type * log(distance) + duration + time_of_day)
summary(alt_model)
