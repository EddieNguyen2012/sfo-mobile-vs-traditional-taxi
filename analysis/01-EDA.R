library(dplyr)
library(ggplot2)
df <- read.csv('data/filtered_data.csv')

summary(df)

df |> filter(total_fare_amount == 0) # Inspected rows where meter_fare_amount are zeros and found 261 rows. Most of them are street ordered. Could be trips that gives errors or drivers waived the fees (family pickup or something)

# Decision: drop rows with meter_fare_amount = 0.
df <- df |> filter(total_fare_amount != 0) 

# Check distributions by boxplot


