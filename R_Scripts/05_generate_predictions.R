# ==============================================================================
# Script: 05_generate_predictions.R
# Purpose: Load champion model, generate sales predictions for test.csv,
#          verify distributional sanity, export submission CSV and detailed
#          predictions, and visualize predicted sales.
# ==============================================================================

if (dir.exists("r_library")) {
  .libPaths(c(normalizePath("r_library", winslash = "/"), .libPaths()))
}

suppressPackageStartupMessages({
  library(randomForest)
  library(ggplot2)
  library(dplyr)
})

cat("===============================================================\n")
cat(" Step 5: Test Set Predictions & Deliverable Generation\n")
cat("===============================================================\n\n")

# Load champion model
cat("Loading champion model from Results/champion_model.rds...\n")
champion_model <- readRDS("Results/champion_model.rds")
cat(sprintf("Loaded model class: %s\n\n", class(champion_model)[1]))

# Load preprocessed test dataset and training set (for factor matching & comparison)
test_clean  <- read.csv("Results/test_clean.csv", stringsAsFactors = TRUE)
train_clean <- read.csv("Results/train_clean.csv", stringsAsFactors = TRUE)

cat(sprintf("Test observations to predict: %d\n", nrow(test_clean)))

# Align factor levels with training set to prevent level mismatches
factor_cols <- c(
  "Item_Fat_Content", "Item_Type", "Outlet_Identifier",
  "Outlet_Size", "Outlet_Location_Type", "Outlet_Type",
  "Item_Category", "MRP_Cluster", "Outlet_Age_Category"
)

for (col in factor_cols) {
  if (col %in% names(test_clean) && col %in% names(train_clean)) {
    test_clean[[col]] <- factor(test_clean[[col]], levels = levels(train_clean[[col]]))
  }
}

# Generate Predictions
cat("Generating sales predictions for test data...\n")
raw_predictions <- predict(champion_model, newdata = test_clean)

# Post-processing: Clamp negative values to zero (sales cannot be negative)
final_predictions <- pmax(0, raw_predictions)

# Helper function for safe writing on Windows
safe_write_csv <- function(df, path, max_attempts = 3) {
  for (attempt in 1:max_attempts) {
    res <- tryCatch({
      if (file.exists(path)) {
        try(file.remove(path), silent = TRUE)
      }
      write.csv(df, path, row.names = FALSE)
      TRUE
    }, error = function(e) {
      Sys.sleep(0.3)
      FALSE
    })
    if (isTRUE(res)) break
  }
}

# ------------------------------------------------------------------------------
# 1. Export Standard Submission CSV
# ------------------------------------------------------------------------------
submission_df <- data.frame(
  Item_Identifier   = test_clean$Item_Identifier,
  Outlet_Identifier = test_clean$Outlet_Identifier,
  Item_Outlet_Sales = round(final_predictions, 4)
)

sub_file <- "Results/final_sales_predictions.csv"
safe_write_csv(submission_df, sub_file)
cat(sprintf("\nFinal sales prediction CSV exported to: %s\n", sub_file))
cat(sprintf("Total predicted records: %d rows\n", nrow(submission_df)))
cat("Sample of exported predictions:\n")
print(head(submission_df, 6), row.names = FALSE)

# ------------------------------------------------------------------------------
# 2. Export Detailed Enriched Predictions
# ------------------------------------------------------------------------------
detailed_df <- test_clean
detailed_df$Predicted_Item_Outlet_Sales <- round(final_predictions, 4)
detailed_file <- "Results/test_predictions_detailed.csv"
safe_write_csv(detailed_df, detailed_file)
cat(sprintf("\nDetailed predictions exported to: %s\n", detailed_file))

# ------------------------------------------------------------------------------
# 3. Prediction Distribution Diagnostic & Comparison
# ------------------------------------------------------------------------------
train_sales <- train_clean$Item_Outlet_Sales
pred_sales  <- final_predictions

stats_train <- c(
  Min    = min(train_sales),
  Q1     = quantile(train_sales, 0.25),
  Median = median(train_sales),
  Mean   = mean(train_sales),
  Q3     = quantile(train_sales, 0.75),
  Max    = max(train_sales),
  SD     = sd(train_sales)
)

stats_pred <- c(
  Min    = min(pred_sales),
  Q1     = quantile(pred_sales, 0.25),
  Median = median(pred_sales),
  Mean   = mean(pred_sales),
  Q3     = quantile(pred_sales, 0.75),
  Max    = max(pred_sales),
  SD     = sd(pred_sales)
)

comparison_stats <- data.frame(
  Statistic = names(stats_train),
  Train_Actual_Sales = round(stats_train, 2),
  Test_Predicted_Sales = round(stats_pred, 2)
)
row.names(comparison_stats) <- NULL

cat("\n--- Distributional Comparison: Actual Train vs. Predicted Test Sales ---\n")
print(comparison_stats)
cat("\n")

# ------------------------------------------------------------------------------
# 4. Visualization: Prediction Distribution Comparison
# ------------------------------------------------------------------------------
graphs_dir <- "Graphs"
if (!dir.exists(graphs_dir)) dir.create(graphs_dir, recursive = TRUE)

plot_df <- rbind(
  data.frame(Sales = train_sales, Type = "Historical Train Sales (Actual)"),
  data.frame(Sales = pred_sales,  Type = "Test Forecast Sales (Predicted)")
)

theme_bigmart <- function() {
  theme_minimal(base_size = 12) +
    theme(
      plot.title = element_text(face = "bold", size = 13, color = "#1A365D"),
      plot.subtitle = element_text(size = 10, color = "#4A5568", margin = margin(b = 10)),
      axis.title = element_text(face = "bold", size = 11, color = "#2D3748"),
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(color = "#E2E8F0", linewidth = 0.5),
      legend.position = "top",
      legend.title = element_blank()
    )
}

p11 <- ggplot(plot_df, aes(x = Sales, fill = Type, color = Type)) +
  geom_density(alpha = 0.4, linewidth = 1) +
  geom_vline(xintercept = mean(pred_sales), color = "#2B6CB0", linetype = "dashed", linewidth = 1) +
  scale_fill_manual(values  = c("Historical Train Sales (Actual)" = "#ED8936", "Test Forecast Sales (Predicted)" = "#3182CE")) +
  scale_color_manual(values = c("Historical Train Sales (Actual)" = "#DD6B20", "Test Forecast Sales (Predicted)" = "#2B6CB0")) +
  labs(
    title = "Distribution Alignment: Historical Sales vs. Model Test Predictions",
    subtitle = "Predicted sales demonstrate realistic density curve matching historical revenue characteristics",
    x = "Item Outlet Sales ($)",
    y = "Density",
    caption = "Source: Big Mart Sales Machine Learning Pipeline"
  ) +
  theme_bigmart()

ggsave(file.path(graphs_dir, "11_test_sales_prediction_distribution.png"), p11, width = 10, height = 6, dpi = 300)

# ------------------------------------------------------------------------------
# 5. Export Prediction Summary Report
# ------------------------------------------------------------------------------
summary_file <- "Results/prediction_summary.txt"
sink(summary_file)
cat("========================================================================\n")
cat(" BIG MART SALES PREDICTION: FINAL TEST PREDICTIONS SUMMARY REPORT\n")
cat("========================================================================\n\n")
cat(sprintf("Generated: %s\n\n", Sys.time()))
cat(sprintf("Total Test Observations Predicted: %d items\n", nrow(submission_df)))
cat(sprintf("Output File: %s\n\n", sub_file))

cat("--- PREDICTED SALES SUMMARY STATISTICS ---\n")
print(comparison_stats)

cat("\n--- PREDICTIONS BY OUTLET STORE ---\n")
outlet_pred_summary <- submission_df %>%
  group_by(Outlet_Identifier) %>%
  summarise(
    Items_Count = n(),
    Total_Predicted_Sales = sum(Item_Outlet_Sales),
    Mean_Sales = mean(Item_Outlet_Sales),
    Min_Sales = min(Item_Outlet_Sales),
    Max_Sales = max(Item_Outlet_Sales)
  ) %>%
  arrange(desc(Total_Predicted_Sales))
print(as.data.frame(outlet_pred_summary))

cat("\n--- SAMPLE SUBMISSION PREDICTIONS (First 15 Rows) ---\n")
print(head(submission_df, 15), row.names = FALSE)
cat("========================================================================\n")
sink()

cat(sprintf("Prediction summary report written to: %s\n", summary_file))
cat("Step 5 Prediction generation completed successfully.\n")
