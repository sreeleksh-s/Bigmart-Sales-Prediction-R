# ==============================================================================
# Big Mart Sales Prediction Using R
# Master Pipeline Orchestrator (main.R)
# ==============================================================================

# Ensure local project library is on path if present
if (dir.exists("r_library")) {
  .libPaths(c(normalizePath("r_library", winslash = "/"), .libPaths()))
}

pipeline_start_time <- Sys.time()

cat("========================================================================\n")
cat("      BIG MART SALES PREDICTION - END-TO-END MACHINE LEARNING PIPELINE\n")
cat("========================================================================\n")
cat(sprintf("Execution Started: %s\n", format(pipeline_start_time, "%Y-%m-%d %H:%M:%S")))
cat(sprintf("R Version:          %s\n", R.version.string))
cat(sprintf("Working Directory:  %s\n", getwd()))
cat("========================================================================\n\n")

# Locate Rscript binary
rscript_bin <- file.path(R.home("bin"), "Rscript")
if (.Platform$OS.type == "windows" && !file.exists(rscript_bin)) {
  rscript_bin <- paste0(rscript_bin, ".exe")
}

run_stage <- function(stage_num, stage_name, script_path) {
  cat(sprintf("\n>>> [STAGE %d/5] Running: %s (%s) <<<\n", stage_num, stage_name, script_path))
  cat("------------------------------------------------------------------------\n")
  stage_start <- Sys.time()
  
  status_code <- 0
  if (file.exists(rscript_bin)) {
    status_code <- system2(rscript_bin, args = c(script_path), stdout = "", stderr = "")
  } else {
    tryCatch({
      stage_env <- new.env(parent = .GlobalEnv)
      sys.source(script_path, envir = stage_env)
    }, error = function(e) {
      cat(sprintf("\n[ERROR] Stage %d execution failed: %s\n", stage_num, conditionMessage(e)))
      status_code <<- 1
    })
  }
  
  elapsed <- as.numeric(difftime(Sys.time(), stage_start, units = "secs"))
  if (status_code == 0) {
    cat(sprintf("\n[SUCCESS] Stage %d completed in %.2f seconds.\n", stage_num, elapsed))
    return(TRUE)
  } else {
    cat(sprintf("\n[ERROR] Stage %d failed with exit code: %d\n", stage_num, status_code))
    return(FALSE)
  }
}

# Execute Pipeline Stages
stages <- list(
  list(num = 1, name = "Data Inspection & Schema Audit",  path = "R_Scripts/01_data_inspection.R"),
  list(num = 2, name = "Exploratory Data Analysis",       path = "R_Scripts/02_exploratory_data_analysis.R"),
  list(num = 3, name = "Data Preprocessing & Splitting",  path = "R_Scripts/03_data_preprocessing.R"),
  list(num = 4, name = "Model Training & Evaluation",     path = "R_Scripts/04_model_training_and_evaluation.R"),
  list(num = 5, name = "Test Predictions Generation",     path = "R_Scripts/05_generate_predictions.R")
)

all_success <- TRUE
for (st in stages) {
  success <- run_stage(st$num, st$name, st$path)
  if (!success) {
    all_success <- FALSE
    cat("\nPipeline halted due to error in stage.\n")
    break
  }
}

total_elapsed <- as.numeric(difftime(Sys.time(), pipeline_start_time, units = "secs"))

cat("\n========================================================================\n")
cat("                         PIPELINE EXECUTION SUMMARY\n")
cat("========================================================================\n")
cat(sprintf("Overall Status:     %s\n", ifelse(all_success, "SUCCESS - All Stages Finished", "FAILED")))
cat(sprintf("Total Runtime:      %.2f seconds (%.2f minutes)\n", total_elapsed, total_elapsed / 60))
cat(sprintf("Completion Time:    %s\n", format(Sys.time(), "%Y-%m-%d %H:%M:%S")))

if (all_success) {
  cat("\nKey Deliverables Generated:\n")
  cat(" [1] Visualizations (Graphs/):\n")
  graphs <- list.files("Graphs", pattern = "\\.png$")
  for (g in graphs) cat(sprintf("     - Graphs/%s\n", g))
  
  cat("\n [2] Evaluation Results & Metrics (Results/):\n")
  if (file.exists("Results/model_evaluation_metrics.csv")) {
    cat("     - Results/model_evaluation_metrics.csv\n")
    metrics_summary <- read.csv("Results/model_evaluation_metrics.csv")
    print(metrics_summary)
  }
  
  cat("\n [3] Final Predictions (Results/):\n")
  cat("     - Results/final_sales_predictions.csv (5,681 test predictions)\n")
  cat("     - Results/test_predictions_detailed.csv\n")
  cat("     - Results/prediction_summary.txt\n")
}
cat("========================================================================\n")
