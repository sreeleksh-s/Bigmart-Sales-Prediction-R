# ==============================================================================
# Script: 01_data_inspection.R
# Purpose: Import raw train and test datasets, inspect structures, identify
#          missing values, empty strings, zero visibility, and categorical
#          inconsistencies without modifying original files.
# ==============================================================================

if (dir.exists("r_library")) {
  .libPaths(c(normalizePath("r_library", winslash = "/"), .libPaths()))
}

cat("===============================================================\n")
cat(" Step 1: Data Import and Structural Inspection\n")
cat("===============================================================\n\n")

# Locate datasets (supports standard names and legacy naming)
train_path <- if (file.exists("Dataset/train.csv")) "Dataset/train.csv" else "Dataset/train_v9rqX0R.csv"
test_path  <- if (file.exists("Dataset/test.csv"))  "Dataset/test.csv"  else "Dataset/test_AbJTz2l (1).csv"

cat(sprintf("Loading training data from: %s\n", train_path))
cat(sprintf("Loading testing data from:  %s\n\n", test_path))

train_raw <- read.csv(train_path, stringsAsFactors = FALSE)
test_raw  <- read.csv(test_path,  stringsAsFactors = FALSE)

# Basic Dimensions
cat(sprintf("Training dataset: %d rows, %d columns\n", nrow(train_raw), ncol(train_raw)))
cat(sprintf("Testing dataset:  %d rows, %d columns\n\n", nrow(test_raw), ncol(test_raw)))

# Variables and Types
cat("--- Variable Names and Types in Training Data ---\n")
var_types_train <- data.frame(
  Variable = names(train_raw),
  Type = sapply(train_raw, class),
  Sample_Values = sapply(train_raw, function(x) paste(head(x, 2), collapse = "; "))
)
print(var_types_train, row.names = FALSE)
cat("\n")

# Summary of Numerical Variables
cat("--- Numerical Variables Summary (Train) ---\n")
num_cols <- names(train_raw)[sapply(train_raw, is.numeric)]
print(summary(train_raw[, num_cols]))
cat("\n")

# Missing Values Analysis
cat("--- Missing Values & Empty Strings (Train) ---\n")
na_counts_train    <- colSums(is.na(train_raw))
empty_counts_train <- sapply(train_raw, function(x) if (is.character(x)) sum(trimws(x) == "", na.rm = TRUE) else 0)
missing_summary_train <- data.frame(
  Variable = names(train_raw),
  NA_Count = na_counts_train,
  Empty_String_Count = empty_counts_train,
  Total_Missing = na_counts_train + empty_counts_train,
  Pct_Missing = round((na_counts_train + empty_counts_train) / nrow(train_raw) * 100, 2)
)
print(missing_summary_train[missing_summary_train$Total_Missing > 0, ], row.names = FALSE)
cat("\n")

cat("--- Missing Values & Empty Strings (Test) ---\n")
na_counts_test    <- colSums(is.na(test_raw))
empty_counts_test <- sapply(test_raw, function(x) if (is.character(x)) sum(trimws(x) == "", na.rm = TRUE) else 0)
missing_summary_test <- data.frame(
  Variable = names(test_raw),
  NA_Count = na_counts_test,
  Empty_String_Count = empty_counts_test,
  Total_Missing = na_counts_test + empty_counts_test,
  Pct_Missing = round((na_counts_test + empty_counts_test) / nrow(test_raw) * 100, 2)
)
print(missing_summary_test[missing_summary_test$Total_Missing > 0, ], row.names = FALSE)
cat("\n")

# Categorical Values Inconsistency Check
cat("--- Inconsistent Values in Item_Fat_Content ---\n")
cat("Train Item_Fat_Content frequency:\n")
print(table(train_raw$Item_Fat_Content))
cat("Test Item_Fat_Content frequency:\n")
print(table(test_raw$Item_Fat_Content))
cat("\n")

# Zero Visibility Anomaly Check
zero_vis_train <- sum(train_raw$Item_Visibility == 0)
zero_vis_test  <- sum(test_raw$Item_Visibility == 0)
cat(sprintf("Zero Item_Visibility records: Train = %d (%.2f%%), Test = %d (%.2f%%)\n\n",
            zero_vis_train, zero_vis_train / nrow(train_raw) * 100,
            zero_vis_test,  zero_vis_test / nrow(test_raw) * 100))

# Outlet Distribution
cat("--- Unique Outlets in Dataset ---\n")
cat(sprintf("Train Outlets (%d unique): %s\n",
            length(unique(train_raw$Outlet_Identifier)),
            paste(sort(unique(train_raw$Outlet_Identifier)), collapse = ", ")))
cat(sprintf("Test Outlets  (%d unique): %s\n\n",
            length(unique(test_raw$Outlet_Identifier)),
            paste(sort(unique(test_raw$Outlet_Identifier)), collapse = ", ")))

# Save text report to Results directory
if (!dir.exists("Results")) dir.create("Results", recursive = TRUE)
report_file <- "Results/data_inspection_report.txt"
sink(report_file)
cat("========================================================================\n")
cat(" BIG MART SALES PREDICTION: DATA INSPECTION & INTEGRITY REPORT\n")
cat("========================================================================\n\n")
cat(sprintf("Date: %s\n\n", Sys.time()))
cat(sprintf("Training Data Dimensions: %d observations, %d features\n", nrow(train_raw), ncol(train_raw)))
cat(sprintf("Testing Data Dimensions:  %d observations, %d features\n\n", nrow(test_raw), ncol(test_raw)))

cat("1. MISSING VALUE AUDIT:\n")
cat("Training Set:\n")
print(missing_summary_train)
cat("\nTesting Set:\n")
print(missing_summary_test)

cat("\n2. ITEM_FAT_CONTENT ANOMALY:\n")
cat("Raw train categories: ", paste(names(table(train_raw$Item_Fat_Content)), collapse = ", "), "\n")
cat("Notice synonymous representations: 'LF', 'low fat', 'Low Fat' and 'reg', 'Regular'\n")

cat("\n3. OUTLET_SIZE AUDIT:\n")
cat("Missing Outlet_Size represents empty strings in both train (2,410) and test (1,606).\n")

cat("\n4. ITEM_VISIBILITY ANOMALY:\n")
cat(sprintf("Item_Visibility contains %d zeroes in train and %d in test.\n", zero_vis_train, zero_vis_test))
cat("A product displayed in an outlet cannot physically have 0.000 visibility.\n")
cat("Imputation strategy: Item-level mean visibility replacement.\n")
cat("========================================================================\n")
sink()

cat(sprintf("Inspection report written to: %s\n", report_file))
cat("Step 1 Data Inspection completed successfully.\n")
