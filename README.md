# San Francisco Airport Taxi Trip Analysis

Eddie Nguyen · MATH 261A, Project 2 · December 14, 2026

## Abstract

This study compares fares for app-booked and dispatched taxi trips from San Francisco International Airport (SFO). After accounting for trip characteristics, the model estimated higher fares for app-booked trips at both distances examined. The estimated gap was smaller at the longer distance.

## Introduction

App-booked trips had a higher median fare, but they also tended to be longer. This raises the main question of the study: Do riders pay different fares depending on how they book when their trips are similar in distance, duration, and pickup time?

## Data Source and Preprocessing

The San Francisco Municipal Transportation Agency publishes taxi trip records under the Open Data Commons Public Domain Dedication and License 1.0. Of the 887,545 SFO trips remaining after initial quality checks, 354 were app-booked or dispatched. Screening for unusual average speeds left 348 trips for analysis. [Dataset](https://data.sf.gov/d/m8hk-2ipk) · [License](https://opendatacommons.org/licenses/pddl/1-0/)

## Methods

The base regression model compares log total fare by booking method while accounting for log distance, duration, and time of day. A second model adds an interaction between booking method and log distance to examine whether the percentage fare gap changes with distance.

## Results

The interaction improved model fit slightly. A partial $F$-test gave $F(1,340)=3.94$ and $p=0.0481$, providing limited evidence that the adjusted fare gap varies with distance.

## Discussion

The results suggest that app booking was associated with higher fares for comparable trips at the distances examined. Few long trips were available, which limits conclusions about longer rides. Waiting time and pickup convenience may also matter to riders and remain open questions for future research.

## AI Use Statement

ChatGPT EDU (OpenAI) [@openai_chatgpt] was used for language polishing, correcting grammar, and Quarto syntax. I drafted the overall workflow, composed codes. I also reviewed and verified all analyses in the draft , interpretations, and conclusions to make sure it reflects my ideas. 
Then I feed each paragraphs to GPT to make sure my grammar are correct and ask for help with how to show the results on Quarto professionally (usage of kable and knitr). Finally, I used it for peer-review to make sure all the requirements are met.

## References

Kutner et al. (2005), Applied Linear Statistical Models, guided the regression methods and assumption checks. The paper includes the full references for the data, software, and background sources.

## Repository Structure

- `analysis/` contains the R scripts for data preparation and exploration.
- `data/` holds the downloaded CSV and filtered trip records locally.
- `paper/` contains the Quarto report, rendered PDF, proposal, and bibliography.

To prepare the data, open `taxi-trip-analysis.Rproj`, save the source CSV as `data/Taxi_Trips_20261116.csv`, and run `analysis/00-Extract+Transform.R` from the project root. The report source is `paper/paper.qmd`.
