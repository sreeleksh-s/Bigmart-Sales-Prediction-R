# ==============================================================================
# Big Mart Sales Prediction Using R
# Package Installation and Environment Verification Script
# ==============================================================================

cat("===============================================================\n")
cat(" Big Mart Sales Prediction: Package Installation & Check\n")
cat("===============================================================\n\n")

# If local project library exists, ensure it is on .libPaths
if (dir.exists("r_library")) {
  .libPaths(c(normalizePath("r_library", winslash = "/"), .libPaths()))
}

# Required packages
required_packages <- c(
  "randomForest", # Random Forest machine learning algorithm
  "ggplot2",      # Grammar of graphics for professional visualizations
  "dplyr",        # Data manipulation and transformations
  "corrplot",     # Correlation matrix visualization
  "Metrics",      # Model evaluation metrics (RMSE, MAE, etc.)
  "gridExtra"     # Multi-panel graph arrangement
)

cat("Target R packages:\n")
for (pkg in required_packages) {
  cat(" -", pkg, "\n")
}
cat("\n")

# Check which packages are missing using requireNamespace
missing_pkgs <- required_packages[!sapply(required_packages, requireNamespace, quietly = TRUE)]

if (length(missing_pkgs) > 0) {
  cat("Missing packages detected:", paste(missing_pkgs, collapse = ", "), "\n")
  cat("Attempting to install missing packages from CRAN...\n")
  tryCatch({
    target_lib <- ifelse(dir.exists("r_library"), "r_library", .libPaths()[1])
    install.packages(missing_pkgs, lib = target_lib, repos = "https://cloud.r-project.org",
                     dependencies = c("Depends", "Imports", "LinkingTo"))
  }, error = function(e) {
    cat("Warning during installation:", conditionMessage(e), "\n")
  })
} else {
  cat("All required packages are already installed and available.\n")
}

# Verify loading of all packages
cat("\nVerifying package loading:\n")
all_loaded <- TRUE
for (pkg in required_packages) {
  loaded <- suppressPackageStartupMessages(require(pkg, character.only = TRUE, quietly = TRUE))
  status <- ifelse(loaded, "[ OK ]", "[FAIL]")
  cat(sprintf(" %-15s %s\n", pkg, status))
  if (!loaded) all_loaded <- FALSE
}

cat("\n")
if (all_loaded) {
  cat("SUCCESS: All required packages are loaded and ready!\n")
} else {
  cat("NOTICE: Some packages could not be loaded. Please ensure internet access is granted or packages are pre-installed.\n")
}
cat("===============================================================\n")
