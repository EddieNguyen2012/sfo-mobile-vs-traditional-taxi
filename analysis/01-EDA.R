library(dplyr)
library(ggplot2)
df <- read.csv('data/filtered_data.csv')

length(df)

df |> filter(total_fare_amount == 0) # Inspected rows where meter_fare_amount are zeros and found 261 rows. Most of them are street ordered. Could be trips that gives errors or drivers waived the fees (family pickup or something)

# Decision: drop rows with meter_fare_amount = 0.
df <- df |> filter(total_fare_amount != 0) 

# Descriptive statistics by order type

df |>
  filter(order_type %in% c("Dispatch", "App-booked")) |>
  group_by(order_type) |>
  summarise(
    `Trip count` = n(),
    `Median fare ($)` = median(total_fare_amount, na.rm = TRUE),
    `Median distance (mi)` = median(distance, na.rm = TRUE) / 1609.344,
    `Median duration (min)` = median(duration, na.rm = TRUE) / 60,
    .groups = "drop"
  ) |>
  rename(`Booking method` = order_type) |>
  kable(
    booktabs = TRUE,
    digits = c(0, 0, 2, 1, 1),
    format.args = list(big.mark = ",")
  )

# Fare vs distance EDA

ggplot(df, aes(x = distance / 1609.344, y = total_fare_amount,
                    color = order_type)) +
  geom_point(size = 0.9, alpha = 0.6) +
  scale_color_manual(values = c(
    "Dispatch" = "#0072B2",
    "App-booked" = "#D55E00"
  )) +
  scale_x_log10() +
  scale_y_log10(labels = function(x) paste0("$", x)) +
  labs(
    x = "Trip distance (miles, log scale)",
    y = "Total fare (log scale)",
    color = "Booking method"
  ) +
  theme_minimal() +
  theme(legend.position = "bottom")

ggplot(data = df, aes(x=duration, y=total_fare_amount)) + geom_point()

# speed check
speed_df <- df |>
  mutate(
    distance_miles = distance / 1609.344,
    duration_hours = duration / 3600,
    avg_mph = distance_miles / duration_hours,
    below_20_mph = avg_mph < 20
  )

ggplot(speed_df, aes(x = avg_mph)) +
  geom_histogram(binwidth = 1, boundary = 0, fill = "grey65", color = "white") +
  geom_vline(xintercept = 20, color = "#B34432", linetype = "dashed") +
  coord_cartesian(xlim = c(0, 60)) +
  labs(x = "Average trip speed (mph)", y = "Number of trips") 

# Decision: cut off <10mph trips

df <- df |> filter(((distance / 1609.344) / (duration / 3600)) >= 10)

speed_df |>
  group_by(order_type) |>
  summarise(
    trips = n(),
    above_60 = sum(avg_mph > 60),
    pct_above_60 = round(100 * above_60 / trips, 2),
    max_mph = round(max(avg_mph), 1),
    .groups = "drop"
  )

# Decision: cut off >60mph trips
