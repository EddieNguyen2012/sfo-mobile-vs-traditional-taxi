library(dplyr)
df <- read.csv('data/Taxi_Trips_20261116.csv')

# Filter invalid rows as instructed from the data description.
is_valid <- function(flag) {
  !grepl("(^|-)(DR|FTR|ST|ET)(-|$)", flag)
}

# Restrict to trips from SFO only and parse trip duration, distance, and meter fare amount to numerical. Use meter fare amount because it excludes other fees that are extras like tolls, gate fees, etc.
# Transformations: trip duration from millisecond to seconds; tip got deducted from total fare to account for only the fee rider had to pay.

filtered_df <- df |> filter(
    sfo_pickup == 1,
    is_valid(qa_flags)
  ) |> mutate(
    duration = as.double(gsub(",", "", fare_time_milliseconds, fixed = TRUE)) / 1000,
    distance = as.double(gsub(",", "", trip_distance_meters, fixed = TRUE)),
    meter_fare = as.double(gsub(",", "", meter_fare_amount, fixed = TRUE)),
    total_fare_amount = as.double(gsub(",", "", total_fare_amount, fixed = TRUE))
  ) |> select(-fare_time_milliseconds, -trip_distance_meters, -meter_fare_amount)


rm(df) # Offload the original df to free some memory.

# Replace hail types to new groups of interests: In-person, Dispatch, and app-booked

hail_map <- c(
  curbstand     = "In person",
  street        = "In person",
  dispatch      = "Dispatch",
  yo_taxi_app   = "App-booked",
  flywheel_app  = "App-booked",
  arro_app      = "App-booked",
  curb_app      = "App-booked",
  flywheel_uber = "App-booked",
  yo_taxi_uber  = "App-booked",
  arro_uber     = "App-booked",
  curb_uber     = "App-booked"
)

filtered_df <- filtered_df |> mutate(order_type = factor(
  hail_map[as.character(filtered_df$hail_type)],
  levels = c("In person", "Dispatch", "App-booked")
)) |> select(-hail_type)

write.csv(filtered_df, file='data/filtered_data.csv', row.names = FALSE)
rm(filtered_df)
