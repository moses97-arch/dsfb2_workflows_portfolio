library(tidyverse)
library(tools)

## Creating md5 checksums of all raw C.elegans data 

# Get directory to c_elegans data and list all files
data_raw_c_elegans <- here::here("data_raw", "c_elegans_data")
files_list <- list.files(data_raw_c_elegans, recursive = TRUE)

# Calculate md5 checksum
md5_raw_data <- tools::md5sum(file.path(data_raw_c_elegans, files_list))
md5_raw_data %>% enframe() -> md5_sums_all

# Change colnames
md5_sums_all$name <- files_list
colnames(md5_sums_all) = c("filename", "value")

# write md5checksum to md5 folder
md5_sums_all %>% write_csv(here::here(
  "data_raw",
  "c_elegans_data",
  "md5",
  "C_elegans_raw_data.md5"
))
