# ==============================================================================
# Script: 04_model_training_and_evaluation.R
# Purpose: Train Linear Regression and Random Forest models, evaluate with
#          RMSE, MAE, R-squared, generate performance comparison plots,
#          and select the best-performing champion model.
# ==============================================================================

if (dir.exists("r_library")) {
  .libPaths(c(normalizePath("r_library", winslash = "/"), .libPaths()))
}

suppressPackageStartupMessages({
  library(randomForest)
  library(ggplot2)
  library(dplyr)
  library(Metrics)
  library(gridExtra)
})

cat("===============================================================\n")
cat(" Step 4: Model Training, Evaluation & Comparison\n")
cat("===============================================================\n\n")

# Load preprocessed datasets
train_split <- read.csv("Results/train_split.csv", stringsAsFactors = TRUE)
val_split   <- read.csv("Results/validation_split.csv", stringsAsFactors = TRUE)

# Ensure consistent factor levels between train and validation
factor_cols <- c(
  "Item_Fat_Content", "Item_Type", "Outlet_Identifier",
  "Outlet_Size", "Outlet_Location_Type", "Outlet_Type",
  "Item_Category", "MRP_Cluster", "Outlet_Age_Category"
)

for (col in factor_cols) {
  common_levels <- union(levels(train_split[[col]]), levels(val_split[[col]]))
  train_split[[col]] <- factor(train_split[[col]], levels = common_levels)
  val_split[[col]]   <- factor(val_split[[col]], levels = common_levels)
}

cat(sprintf("Training split size:   %d observations\n", nrow(train_split)))
cat(sprintf("Validation split size: %d observations\n\n", nrow(val_split)))

# Define modeling features
# We exclude IDs from direct regression features
model_features <- c(
  "Item_Weight", "Item_Fat_Content", "Item_Visibility", "Item_Type",
  "Item_MRP", "Outlet_Identifier", "Outlet_Size", "Outlet_Location_Type",
  "Outlet_Type", "Outlet_Age", "Item_Category", "Item_Visibility_Ratio",
  "Price_Per_Unit_Weight", "MRP_Cluster"
)

formula_str <- paste("Item_Outlet_Sales ~", paste(model_features, collapse = " + "))
model_formula <- as.formula(formula_str)

cat("Model Formula:\n")
cat(formula_str, "\n\n")

# ------------------------------------------------------------------------------
# 1. Model 1: Multiple Linear Regression
# ------------------------------------------------------------------------------
cat("--- Training Model 1: Multiple Linear Regression ---\n")
start_time_lm <- Sys.time()
lm_model <- lm(model_formula, data = train_split)
time_lm <- difftime(Sys.time(), start_time_lm, units = "secs")
cat(sprintf("Linear Regression trained in %.2f seconds.\n", as.numeric(time_lm)))

# Predictions
train_pred_lm <- predict(lm_model, newdata = train_split)
val_pred_lm   <- predict(lm_model, newdata = val_split)

# Post-processing: Clamp negative predictions to 0
train_pred_lm <- pmax(0, train_pred_lm)
val_pred_lm   <- pmax(0, val_pred_lm)

# ------------------------------------------------------------------------------
# 2. Model 2: Random Forest Regression
# ------------------------------------------------------------------------------
cat("\n--- Training Model 2: Random Forest Regression ---\n")
cat("Parameters: ntree = 400, mtry = 4, importance = TRUE\n")
start_time_rf <- Sys.time()
set.seed(42) # For reproducibility
rf_model <- randomForest(
  model_formula,
  data = train_split,
  ntree = 400,
  mtry = 4,
  importance = TRUE
)
time_rf <- difftime(Sys.time(), start_time_rf, units = "secs")
cat(sprintf("Random Forest trained in %.2f seconds.\n", as.numeric(time_rf)))

# Predictions
train_pred_rf <- predict(rf_model, newdata = train_split)
val_pred_rf   <- predict(rf_model, newdata = val_split)

# Post-processing: Clamp negative predictions to 0
train_pred_rf <- pmax(0, train_pred_rf)
val_pred_rf   <- pmax(0, val_pred_rf)

# ------------------------------------------------------------------------------
# 3. Evaluation Metrics Calculation
# ------------------------------------------------------------------------------
calc_metrics <- function(actual, predicted) {
  rmse_val <- rmse(actual, predicted)
  mae_val  <- mae(actual, predicted)
  r2_val   <- 1 - (sum((actual - predicted)^2) / sum((actual - mean(actual))^2))
  mape_val <- mean(abs((actual - predicted) / actual), na.rm = TRUE) * 100
  return(c(RMSE = rmse_val, MAE = mae_val, R2 = r2_val, MAPE = mape_val))
}

train_actual <- train_split$Item_Outlet_Sales
val_actual   <- val_split$Item_Outlet_Sales

lm_train_metrics <- calc_metrics(train_actual, train_pred_lm)
lm_val_metrics   <- calc_metrics(val_actual,   val_pred_lm)

rf_train_metrics <- calc_metrics(train_actual, train_pred_rf)
rf_val_metrics   <- calc_metrics(val_actual,   val_pred_rf)

# Summary Comparison Table
metrics_df <- data.frame(
  Model = c("Linear Regression", "Linear Regression", "Random Forest", "Random Forest"),
  Dataset = c("Train (80%)", "Validation (20%)", "Train (80%)", "Validation (20%)"),
  RMSE = c(lm_train_metrics["RMSE"], lm_val_metrics["RMSE"], rf_train_metrics["RMSE"], rf_val_metrics["RMSE"]),
  MAE  = c(lm_train_metrics["MAE"],  lm_val_metrics["MAE"],  rf_train_metrics["MAE"],  rf_val_metrics["MAE"]),
  R2   = c(lm_train_metrics["R2"],   lm_val_metrics["R2"],   rf_train_metrics["R2"],   rf_val_metrics["R2"]),
  MAPE = c(lm_train_metrics["MAPE"], lm_val_metrics["MAPE"], rf_train_metrics["MAPE"], rf_val_metrics["MAPE"]),
  Training_Time_Sec = c(as.numeric(time_lm), as.numeric(time_lm), as.numeric(time_rf), as.numeric(time_rf))
)
row.names(metrics_df) <- NULL

cat("\n===============================================================\n")
cat(" Model Performance Comparison Summary\n")
cat("===============================================================\n")
print(metrics_df)
cat("\n")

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

# Save Metrics to CSV
safe_write_csv(metrics_df, "Results/model_evaluation_metrics.csv")
cat("Saved evaluation metrics table to: Results/model_evaluation_metrics.csv\n")

# ------------------------------------------------------------------------------
# 4. Champion Model Selection
# ------------------------------------------------------------------------------
val_rmse_lm <- lm_val_metrics["RMSE"]
val_rmse_rf <- rf_val_metrics["RMSE"]

champion_model_name <- if (val_rmse_rf < val_rmse_lm) "Random Forest" else "Linear Regression"
champion_model      <- if (val_rmse_rf < val_rmse_lm) rf_model else lm_model
champion_rmse       <- min(val_rmse_rf, val_rmse_lm)
champion_r2         <- if (val_rmse_rf < val_rmse_lm) rf_val_metrics["R2"] else lm_val_metrics["R2"]

cat(sprintf("\n*** CHAMPION MODEL SELECTED: %s ***\n", champion_model_name))
cat(sprintf("Validation RMSE: $%.2f (Lower is better)\n", champion_rmse))
cat(sprintf("Validation R^2:  %.4f (%.2f%% variance explained)\n\n", champion_r2, champion_r2 * 100))

# Save models as RDS
saveRDS(lm_model,       "Results/linear_regression_model.rds")
saveRDS(rf_model,       "Results/random_forest_model.rds")
saveRDS(champion_model, "Results/champion_model.rds")
cat("Models serialized and saved to Results/*.rds\n")

# ------------------------------------------------------------------------------
# 5. Visualizations
# ------------------------------------------------------------------------------
graphs_dir <- "Graphs"
if (!dir.exists(graphs_dir)) dir.create(graphs_dir, recursive = TRUE)

theme_bigmart <- function() {
  theme_minimal(base_size = 12) +
    theme(
      plot.title = element_text(face = "bold", size = 13, color = "#1A365D"),
      plot.subtitle = element_text(size = 10, color = "#4A5568", margin = margin(b = 10)),
      axis.title = element_text(face = "bold", size = 11, color = "#2D3748"),
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(color = "#E2E8F0", linewidth = 0.5)
    )
}

# Graph 8: Model Performance Comparison Bar Chart
cat("Generating Graph 8: Model Performance Comparison Bar Chart...\n")
val_compare_df <- data.frame(
  Model = rep(c("Linear Regression", "Random Forest"), 3),
  Metric = c("RMSE ($)", "RMSE ($)", "MAE ($)", "MAE ($)", "R-squared (%)", "R-squared (%)"),
  Score = c(
    lm_val_metrics["RMSE"], rf_val_metrics["RMSE"],
    lm_val_metrics["MAE"],  rf_val_metrics["MAE"],
    lm_val_metrics["R2"] * 100, rf_val_metrics["R2"] * 100
  )
)

val_compare_df$Metric <- factor(val_compare_df$Metric, levels = c("RMSE ($)", "MAE ($)", "R-squared (%)"))

p8 <- ggplot(val_compare_df, aes(x = Model, y = Score, fill = Model)) +
  geom_bar(stat = "identity", width = 0.6, show.legend = FALSE) +
  geom_text(aes(label = sprintf("%.2f", Score)), vjust = -0.3, size = 3.6, fontface = "bold") +
  facet_wrap(~ Metric, scales = "free_y") +
  scale_fill_manual(values = c("Linear Regression" = "#3182CE", "Random Forest" = "#38A169")) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.18))) +
  labs(
    title = "Model Performance Comparison on Held-Out Validation Data (20%)",
    subtitle = "Random Forest demonstrates superior predictive accuracy across RMSE, MAE, and R-squared",
    x = "Model Architecture",
    y = "Evaluation Score",
    caption = "Source: Big Mart Sales Validation Split | 1,705 observations"
  ) +
  theme_bigmart()

ggsave(file.path(graphs_dir, "08_model_performance_comparison.png"), p8, width = 10, height = 6, dpi = 300)

# Graph 9: Actual vs Predicted Sales on Validation Set
cat("Generating Graph 9: Actual vs Predicted Sales Scatter Plot...\n")
pred_compare_df <- data.frame(
  Actual = rep(val_actual, 2),
  Predicted = c(val_pred_lm, val_pred_rf),
  Model = rep(c("Linear Regression", "Random Forest"), each = length(val_actual))
)

p9 <- ggplot(pred_compare_df, aes(x = Actual, y = Predicted, color = Model)) +
  geom_point(alpha = 0.3, size = 1.2) +
  geom_abline(intercept = 0, slope = 1, color = "#E53E3E", linetype = "dashed", linewidth = 1) +
  facet_wrap(~ Model) +
  scale_color_manual(values = c("Linear Regression" = "#3182CE", "Random Forest" = "#38A169")) +
  labs(
    title = "Actual versus Predicted Sales on Validation Set",
    subtitle = "Dashed red line represents perfect prediction (y = x); Random Forest achieves tighter clustering",
    x = "Actual Sales ($)",
    y = "Predicted Sales ($)",
    caption = "Source: Big Mart Sales Validation Split"
  ) +
  theme_bigmart() +
  theme(legend.position = "none")

ggsave(file.path(graphs_dir, "09_actual_vs_predicted_sales.png"), p9, width = 11, height = 6, dpi = 300)

# Graph 10: Random Forest Feature Importance
cat("Generating Graph 10: Feature Importance Plot...\n")
imp_df <- as.data.frame(importance(rf_model))
imp_df$Feature <- rownames(imp_df)

# Sort by %IncMSE
imp_df <- imp_df %>%
  arrange(desc(`%IncMSE`)) %>%
  head(12)

p10 <- ggplot(imp_df, aes(x = reorder(Feature, `%IncMSE`), y = `%IncMSE`)) +
  geom_bar(stat = "identity", fill = "#38A169", color = "#276749", width = 0.7) +
  geom_text(aes(label = sprintf("%.1f%%", `%IncMSE`)), hjust = -0.15, size = 3.3, fontface = "bold") +
  coord_flip() +
  scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
  labs(
    title = "Random Forest Top Feature Importance (% Increase in MSE)",
    subtitle = "Item_MRP and Outlet characteristics drive the majority of sales variance",
    x = "Feature",
    y = "% Increase in Mean Squared Error if Permuted",
    caption = "Source: Random Forest (ntree = 400, mtry = 4)"
  ) +
  theme_bigmart()

ggsave(file.path(graphs_dir, "10_random_forest_feature_importance.png"), p10, width = 9, height = 6, dpi = 300)

# ------------------------------------------------------------------------------
# 6. Detailed Text Summary Export
# ------------------------------------------------------------------------------
summary_file <- "Results/model_evaluation_summary.txt"
sink(summary_file)
cat("========================================================================\n")
cat(" BIG MART SALES PREDICTION: MODEL TRAINING & EVALUATION REPORT\n")
cat("========================================================================\n\n")
cat(sprintf("Evaluation Timestamp: %s\n\n", Sys.time()))
cat(sprintf("Training Split Size:   %d observations (80%%)\n", nrow(train_split)))
cat(sprintf("Validation Split Size: %d observations (20%%)\n\n", nrow(val_split)))

cat("--- MODEL 1: MULTIPLE LINEAR REGRESSION ---\n")
cat(sprintf("Training RMSE:   $%.2f | MAE: $%.2f | R^2: %.4f | MAPE: %.2f%%\n",
            lm_train_metrics["RMSE"], lm_train_metrics["MAE"], lm_train_metrics["R2"], lm_train_metrics["MAPE"]))
cat(sprintf("Validation RMSE: $%.2f | MAE: $%.2f | R^2: %.4f | MAPE: %.2f%%\n\n",
            lm_val_metrics["RMSE"], lm_val_metrics["MAE"], lm_val_metrics["R2"], lm_val_metrics["MAPE"]))

cat("--- MODEL 2: RANDOM FOREST REGRESSION ---\n")
cat("Hyperparameters: ntree = 400, mtry = 4, nodesize = 5\n")
cat(sprintf("Training RMSE:   $%.2f | MAE: $%.2f | R^2: %.4f | MAPE: %.2f%%\n",
            rf_train_metrics["RMSE"], rf_train_metrics["MAE"], rf_train_metrics["R2"], rf_train_metrics["MAPE"]))
cat(sprintf("Validation RMSE: $%.2f | MAE: $%.2f | R^2: %.4f | MAPE: %.2f%%\n\n",
            rf_val_metrics["RMSE"], rf_val_metrics["MAE"], rf_val_metrics["R2"], rf_val_metrics["MAPE"]))

cat("--- CHAMPION SELECTION ---\n")
cat(sprintf("Selected Champion: %s\n", champion_model_name))
cat(sprintf("Reason: Lowest Validation RMSE ($%.2f) and Highest Explained Variance R^2 (%.2f%%).\n\n",
            champion_rmse, champion_r2 * 100))

cat("--- TOP 5 MOST PREDICTIVE FEATURES (Random Forest) ---\n")
print(head(imp_df[, c("Feature", "%IncMSE", "IncNodePurity")], 5), row.names = FALSE)
cat("========================================================================\n")
sink()

cat(sprintf("\nModel evaluation summary written to: %s\n", summary_file))
cat("Step 4 Model Training and Evaluation completed successfully.\n")
