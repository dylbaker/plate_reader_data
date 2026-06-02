library(rmarkdown)
library(purrr)

# Set working directory to wherever run_all.R lives
script_dir <- dirname(rstudioapi::getSourceEditorContext()$path)  # if running in RStudio

# Or discover them automatically if they follow a naming pattern
rmd_files <- list.files(
  path       = "./rawdata_processing_scripts", #Where are the rmd files to be run?
  pattern    = "\\.Rmd$", #What is the file ending
  full.names = TRUE #Keep the full path
)

log_file <- file("run_all_log.txt", open = "wt") #Have a separate error file to parse in case any debugging needs to happen

# ---- Run each Rmd ----
results <- map(rmd_files, ~ {
  current_file <- .x
  message("Running: ", current_file)
  
  tryCatch(
    {
      temp_script <- tempfile(fileext = ".R")
      knitr::purl(input = current_file, output = temp_script, quiet = TRUE)
      
      script_env <- new.env()
      
      withCallingHandlers(
        {
          source("setup.R", local = script_env)
          source(temp_script, local = script_env)
        },
        message = function(m) {
          cat("[MESSAGE]", current_file, "-", conditionMessage(m), file = log_file)
          invokeRestart("muffleMessage")
        },
        warning = function(w) {
          cat("[WARNING]", current_file, "-", conditionMessage(w), "\n", file = log_file)
          invokeRestart("muffleWarning")
        }
      )
      
      file.remove(temp_script)
      message("  Completed: ", current_file)
      list(file = current_file, status = "success", error = NA)
    },
    error = function(e) {
      # Errors are caught here — walk continues to next file
      cat("[ERROR]", current_file, "-", conditionMessage(e), "\n", file = log_file)
      message("  Failed: ", current_file, " — see log for details")
      list(file = current_file, status = "failed", error = conditionMessage(e))
    }
  )
})

# ---- Close log ----
close(log_file)

# ---- Print summary ----
results |>
  map_df(~ as.data.frame(.x)) |>
  print()

message("Processing Complete. Check run_all_log.txt for warnings.")
