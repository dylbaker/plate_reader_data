# Dylan Baker 01/31/22
#source("NOAA_omics_functions.R") to use
#Contains useful importing functions for plate reader data, plot settings, and extracting standard errors from growthrates calculations

#List of packages used generally
library(tidyverse)
library(ggpubr)


read_data <- function(file_list, skip = NULL) {
  skip <- ifelse(is.null(skip), 0, skip)
  read_csv(file_list,
           lazy = T,
          progress = T,
           skip = skip,
           col_types = cols(`Mean RFU [chlA:465,680]` = col_double(),
                            `Mean RFU [chlA:465,685]` = col_double(),
                            `Mean RFU [PC:630,660]` = col_double(),
                            )) |>
    dplyr::rename_with(~ case_when(. == 'Reading Date/Time' ~ 'read_time',
                                   . == 'Mean RFU [chlA:465,680]' ~ 'chlA',
                                   . == 'Mean RFU [chlA:465,685]' ~ 'chlA',
                                   . == 'Mean RFU [PC:630,660]' ~ 'PC',
                                   T ~ .)) |>
    #Extract plate information and species from each file to aid in isolate mapping.
    mutate(filename = file_list,
           read_day = as.numeric(str_extract(str_extract(file_list, 
                                                         pattern = "(\\d\\d|\\d).csv"), 
                                             pattern = "(\\d\\d|\\d)")),
           Plate = as.numeric(str_extract(str_extract(file_list, 
                                                      pattern = "plate_\\d\\d|plate_\\d"),
                                          pattern = "\\d\\d|\\d")),
           read_time = mdy_hm(read_time))
}

