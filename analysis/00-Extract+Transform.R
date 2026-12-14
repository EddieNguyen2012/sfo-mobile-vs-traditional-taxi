library(dplyr)
df <- read.csv('data/Taxi_Trips_20261116.csv')

# Filter invalid rows as instructed from the data description.
is_valid <- function(flag) {
  !grepl("(^|-)(DR|FTR|ST|ET)(-|$)", flag)
}

# Restrict to trips from SFO only and parse trip duration, distance, and meter fare amount to numerical. Use meter fare amount because it excludes other fees that are extras like tolls, gate fees, etc.
# Transformations: trip duration calculated using start time and end time; tip got deducted from total fare to account for only the fee rider had to pay.

parse_trip_time <- function(x) {
  as.POSIXct(trimws(x),
             format = "%Y/%m/%d %I:%M:%S %p",
             tz = "America/Los_Angeles")
}


filtered_df <- df |> filter(
    sfo_pickup == 1,
    is_valid(qa_flags),
    hail_type != 'curbstand', hail_type != 'street'
  ) |> mutate(
    start_dt = parse_trip_time(start_time_local),
    end_dt = parse_trip_time(end_time_local),
    duration = as.numeric(difftime(end_dt, start_dt, units = "secs")),
    distance = as.double(gsub(",", "", trip_distance_meters, fixed = TRUE)) / 1609.344,
    meter_fare = as.double(gsub(",", "", meter_fare_amount, fixed = TRUE)),
    total_fare_amount = as.double(gsub(",", "", total_fare_amount, fixed = TRUE))
  ) |> select(-fare_time_milliseconds, -trip_distance_meters, -meter_fare_amount)


rm(df) # Offload the original df to free some memory.

# Replace hail types to new groups of interests: In-person, Dispatch, and app-booked

hail_map <- c(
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
  levels = c("Dispatch", "App-booked")
))|> select(-hail_type)

# Map start time to time of a day

get_time_of_day <- function(hour) {
  if (is.na(hour) || hour < 0 || hour > 23) {
    return(NA_character_)
  }
  
  if (hour < 6) {
    return("Night")
  } else if (hour < 12) {
    return("Morning")
  } else if (hour < 18) {
    return("Afternoon")
  } else if (hour < 22) {
    return("Evening")
  } else {
    return("Night")
  }
}

filtered_df <- filtered_df |>
  mutate(
    start_time = parse_trip_time(start_time_local),
    pickup_hour = as.integer(format(start_time, "%H", tz = "America/Los_Angeles")),
    time_of_day = vapply(pickup_hour, get_time_of_day, character(1))
  )

filtered_df <- filtered_df |> select(time_of_day, distance, duration, order_type, total_fare_amount) |> filter(total_fare_amount != 0, duration > 0)

write.csv(filtered_df, file='data/filtered_data.csv', row.names = FALSE)
rm(filtered_df)
