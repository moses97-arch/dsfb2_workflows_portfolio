library(tidyverse)
library(readxl)

## Load the c_elegans dataset
c_elegans_population <- read_excel(here::here(
  "data_raw",
  "CE.LIQ.FLOW.062_Tidydata.xlsx"
), sheet = 1)

## Check if the columns are the right data type
str(c_elegans_population) # rawData num, compName chr, compConcentration chr

## Find the different chemicals used in the dataset and find the negative control

## Convert compConcentration from chr to numeric
c_elegans_population$compConcentration <- as.numeric(c_elegans_population$compConcentration)

## Certain value got converted to NA find row with NA value
sum(is.na(c_elegans_population$compConcentration)) # Only 1 NA value
which(is.na(c_elegans_population$compConcentration)) # row 260 if we include the header row in excel file contains NA value
# In this row a comma is used instead of a dot.

## Load the dataset excel dataset again but convert the comma to a dot
c_elegans_population <- read_excel(here::here(
  "data_raw",
  "CE.LIQ.FLOW.062_Tidydata.xlsx"
), sheet = 1)

c_elegans_population <- c_elegans_population[!is.na(c_elegans_population$RawData)]
c_elegans_population <- c_elegans_population %>% mutate(compConcentration = str_replace(compConcentration, ",", "."))
c_elegans_population$compConcentration <- as.numeric(c_elegans_population$compConcentration)

sum(is.na(c_elegans_population$compConcentration)) # 0 NA values now

## Now all data types are accurate

## Make a scatterplot with compConc on x-axis and RawData on y-axis and differentiate points with chemicals
c_elegans_population %>%
  ggplot(aes(x = compConcentration, y = RawData)) +
  geom_jitter(aes(color = compName, shape = expType), width = 0.1) +
  scale_x_log10() +
  labs(title = "C.elegans offspring count after exposure to different chemicals",
       x = "Concentration (log10)", y ="Absolute offspring count",
       color = "Chemical", shape = "Experiment type") +
  theme_bw()

# Calculate value that converts controlNegative rows to a mean of 1. 
c_elegans_population %>% filter(expType=="controlNegative") %>% summarise(mean_standard=mean(RawData, na.rm = TRUE)) %>%
  pull(mean_standard)-> scale_value

# Scale all rawdata values by that value to normalize it
c_elegans_population %>% mutate(rawdata_normalized=RawData / scale_value) -> c_elegans_population_normalized

# Create new scatterplot with normalized values
c_elegans_population_normalized %>%
  ggplot(aes(x = compConcentration, y = rawdata_normalized)) +
  geom_jitter(aes(color = compName, shape = expType), width = 0.1, height = 0) +
  scale_x_log10() + 
  labs(title = "C. elegans offspring count after exposure to different chemicals",
       x = "Concentration (log10)", y ="Offspring relative to negative control",
       color = "Chemical", shape = "Experiment type") +
  theme_bw()

c_elegans_population_normalized %>%
  filter(expType == "controlNegative") %>%
  summarise(mean_normalized = mean(rawdata_normalized)) 


view(c_elegans_population_normalized %>% 
  group_by(compName, compConcentration) %>%
  summarise(mean_relative = mean(rawdata_normalized), stdev = sd(rawdata_normalized)))


