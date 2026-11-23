library(tidyverse)
library(readxl)

## Load the c_elegans dataset
c_elegans_population <- read_excel(here::here(
  "data_raw",
  "CE.LIQ.FLOW.062_Tidydata.xlsx"
), sheet = 1)

## Check if the columns are the right data type
str(c_elegans_population) # rawData num, compName chr, compConcentration chr

## Convert compConcentration from chr to numeric
c_elegans_population$compConcentration <- as.numeric(c_elegans_population$compConcentration, )

## Certain value got converted to NA find row with NA value
sum(is.na(c_elegans_population$compConcentration)) # Only 1 NA value
which(is.na(c_elegans_population$compConcentration)) # row 260 if we include the header row in excel file contains NA value
# In this row a comma is used instead of a dot.

## Load the dataset excel dataset again but convert the comma to a dot
c_elegans_population <- read_excel(here::here(
  "data_raw",
  "CE.LIQ.FLOW.062_Tidydata.xlsx"
), sheet = 1)

c_elegans_population <- c_elegans_population %>% mutate(compConcentration = str_replace(compConcentration, ",", "."))
c_elegans_population$compConcentration <- as.numeric(c_elegans_population$compConcentration)

sum(is.na(c_elegans_population$compConcentration)) # 0 NA values now

str(c_elegans_population)
## Now all data types are accurate

## Make a scatterplot with compConc on x-axis and RawData on y-axis and differentiate points with chemicals
c_elegans_population %>%
  ggplot(aes(x = compConcentration, y = RawData)) +
  geom_jitter(aes(color = compName, shape = expType), width = 0.1) +
  scale_x_log10() +
  labs(title = "C.elegans offspring growth after exposure to different chemicals",
       x = "Concentration (log10)", y ="Number of offspring") +
  theme_bw()

