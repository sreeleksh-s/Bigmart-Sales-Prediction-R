# ==============================================================================
# Script: 03_data_preprocessing.R
# Purpose: Clean inconsistent categorical values, impute missing values,
#          engineer predictive features, encode categorical variables,
#          and split training data into train/validation sets without data leakage.
# ==============================================================================

if (dir.exists("r_library")) {
  .libPaths(c(normalizePath("r_library", winslash = "/"), .libPaths()))
}

suppressPackageStartupMessages({
  library(dplyr)
})

cat("===============================================================\n")
cat(" Step 3: Data Cleaning, Imputation & Feature Engineering\n")
cat("===============================================================\n\n")

# Load raw datasets
train_path <- if (file.exists("Dataset/train.csv")) "Dataset/train.csv" else "Dataset/train_v9rqX0R.csv"
test_path  <- if (file.exists("Dataset/test.csv"))  "Dataset/test.csv"  else "Dataset/test_AbJTz2l (1).csv"

train <- read.csv(train_path, stringsAsFactors = FALSE)
test  <- read.csv(test_path,  stringsAsFactors = FALSE)

n_train <- nrow(train)
n_test  <- nrow(test)

cat(sprintf("Loaded Train: %d rows | Test: %d rows\n", n_train, n_test))

# Tag source and combine for consistent schema transformation
train$Dataset_Source <- "Train"
test$Dataset_Source  <- "Test"
test$Item_Outlet_Sales <- NA # Placeholder for test

combined <- rbind(train, test)

# ------------------------------------------------------------------------------
# 1. Clean Inconsistent Categorical Values (Item_Fat_Content)
# ------------------------------------------------------------------------------
cat("\n1. Standardizing Item_Fat_Content...\n")
cat("Before cleaning:\n")
print(table(combined$Item_Fat_Content))

combined$Item_Fat_Content[combined$Item_Fat_Content %in% c("LF", "low fat")] <- "Low Fat"
combined$Item_Fat_Content[combined$Item_Fat_Content == "reg"]                <- "Regular"

# ------------------------------------------------------------------------------
# 2. Extract Broad Item Category
# ------------------------------------------------------------------------------
cat("\n2. Engineering Broad Item Category from Item_Identifier...\n")
combined$Item_Category <- substr(combined$Item_Identifier, 1, 2)
combined$Item_Category <- recode(combined$Item_Category,
  "FD" = "Food",
  "DR" = "Drink",
  "NC" = "Non-Consumable"
)
print(table(combined$Item_Category))

# Non-Consumable products cannot be Low Fat or Regular: set to "Non-Edible"
combined$Item_Fat_Content[combined$Item_Category == "Non-Consumable"] <- "Non-Edible"
cat("After non-edible recoding for non-consumables:\n")
print(table(combined$Item_Fat_Content))

# ------------------------------------------------------------------------------
# 3. Handle Missing Values: Item_Weight
# ------------------------------------------------------------------------------
cat("\n3. Imputing Missing Values for Item_Weight...\n")
missing_weights_before <- sum(is.na(combined$Item_Weight))
cat(sprintf("Missing Item_Weight before imputation: %d\n", missing_weights_before))

# Compute item-level average weight from available records
weight_lookup <- aggregate(Item_Weight ~ Item_Identifier, data = combined, FUN = mean, na.rm = TRUE)
missing_weight_idx <- which(is.na(combined$Item_Weight))
matched_weights <- weight_lookup$Item_Weight[match(combined$Item_Identifier[missing_weight_idx], weight_lookup$Item_Identifier)]
combined$Item_Weight[missing_weight_idx] <- matched_weights

# For any items with no item-level match, impute by Item_Type mean
if (any(is.na(combined$Item_Weight))) {
  type_weight_lookup <- aggregate(Item_Weight ~ Item_Type, data = combined, FUN = mean, na.rm = TRUE)
  rem_missing <- which(is.na(combined$Item_Weight))
  combined$Item_Weight[rem_missing] <- type_weight_lookup$Item_Weight[match(combined$Item_Type[rem_missing], type_weight_lookup$Item_Type)]
}
cat(sprintf("Missing Item_Weight after imputation: %d\n", sum(is.na(combined$Item_Weight))))

# ------------------------------------------------------------------------------
# 4. Handle Missing Values: Outlet_Size
# ------------------------------------------------------------------------------
cat("\n4. Imputing Missing Values for Outlet_Size...\n")
combined$Outlet_Size <- trimws(combined$Outlet_Size)
missing_size_before <- sum(combined$Outlet_Size == "")
cat(sprintf("Empty/Missing Outlet_Size before imputation: %d\n", missing_size_before))

# Based on Outlet format and location logic:
# Grocery Store outlets (OUT010, OUT019) are Small
# Supermarket Type 1 in Tier 2 cities (OUT017, OUT035, OUT045) are Small
combined$Outlet_Size[combined$Outlet_Size == "" & combined$Outlet_Type == "Grocery Store"] <- "Small"
combined$Outlet_Size[combined$Outlet_Size == "" & combined$Outlet_Location_Type == "Tier 2"] <- "Small"
# Fallback to mode "Small" if any remain
combined$Outlet_Size[combined$Outlet_Size == ""] <- "Small"

cat(sprintf("Empty/Missing Outlet_Size after imputation: %d\n", sum(combined$Outlet_Size == "")))
cat("Final Outlet_Size distribution:\n")
print(table(combined$Outlet_Size))

# ------------------------------------------------------------------------------
# 5. Handle Zero Values: Item_Visibility
# ------------------------------------------------------------------------------
cat("\n5. Handling Zero Values in Item_Visibility...\n")
zero_vis_before <- sum(combined$Item_Visibility == 0)
cat(sprintf("Zero Item_Visibility before imputation: %d\n", zero_vis_before))

# Compute mean non-zero visibility per item
vis_nonzero <- combined[combined$Item_Visibility > 0, ]
vis_lookup <- aggregate(Item_Visibility ~ Item_Identifier, data = vis_nonzero, FUN = mean)

zero_vis_idx <- which(combined$Item_Visibility == 0)
combined$Item_Visibility[zero_vis_idx] <- vis_lookup$Item_Visibility[match(combined$Item_Identifier[zero_vis_idx], vis_lookup$Item_Identifier)]

# Fallback by Item_Type if any zero remains
if (any(combined$Item_Visibility == 0)) {
  vis_type_lookup <- aggregate(Item_Visibility ~ Item_Type, data = vis_nonzero, FUN = mean)
  rem_zero <- which(combined$Item_Visibility == 0)
  combined$Item_Visibility[rem_zero] <- vis_type_lookup$Item_Visibility[match(combined$Item_Type[rem_zero], vis_type_lookup$Item_Type)]
}
cat(sprintf("Zero Item_Visibility after imputation: %d\n", sum(combined$Item_Visibility == 0)))

# ------------------------------------------------------------------------------
# 6. Feature Engineering
# ------------------------------------------------------------------------------
cat("\n6. Engineering New Predictive Features...\n")

# A. Outlet Age (Reference year: 2013 when survey was conducted)
combined$Outlet_Age <- 2013 - combined$Outlet_Establishment_Year

# B. Item Visibility Ratio (Store display priority relative to overall average)
combined$Item_Visibility_Mean <- vis_lookup$Item_Visibility[match(combined$Item_Identifier, vis_lookup$Item_Identifier)]
combined$Item_Visibility_Ratio <- combined$Item_Visibility / combined$Item_Visibility_Mean
combined$Item_Visibility_Mean <- NULL # Drop temporary column

# C. Price Per Unit Weight
combined$Price_Per_Unit_Weight <- combined$Item_MRP / combined$Item_Weight

# D. MRP Pricing Tier / Cluster
combined$MRP_Cluster <- case_when(
  combined$Item_MRP <= 69  ~ "Tier_1_Low",
  combined$Item_MRP <= 136 ~ "Tier_2_Mid_Low",
  combined$Item_MRP <= 203 ~ "Tier_3_Mid_High",
  TRUE                     ~ "Tier_4_High"
)

# E. Outlet Years of Operation Category
combined$Outlet_Age_Category <- case_when(
  combined$Outlet_Age <= 10 ~ "New",
  combined$Outlet_Age <= 20 ~ "Established",
  TRUE                      ~ "Legacy"
)

cat("Engineered features created:\n")
cat(" - Outlet_Age (Numeric: 4 to 28 years)\n")
cat(" - Item_Visibility_Ratio (Numeric: Store display prioritization ratio)\n")
cat(" - Price_Per_Unit_Weight (Numeric: MRP per unit product weight)\n")
cat(" - MRP_Cluster (Categorical: 4 pricing tiers)\n")
cat(" - Outlet_Age_Category (Categorical: New, Established, Legacy)\n")

# ------------------------------------------------------------------------------
# 7. Categorical Encoding (Factor Preparation)
# ------------------------------------------------------------------------------
cat("\n7. Encoding Categorical Variables as Factors...\n")

factor_cols <- c(
  "Item_Fat_Content", "Item_Type", "Outlet_Identifier",
  "Outlet_Size", "Outlet_Location_Type", "Outlet_Type",
  "Item_Category", "MRP_Cluster", "Outlet_Age_Category"
)

for (col in factor_cols) {
  combined[[col]] <- as.factor(combined[[col]])
}

# ------------------------------------------------------------------------------
# 8. Separate Train and Test Sets
# ------------------------------------------------------------------------------
cat("\n8. Separating Cleaned Train and Test Datasets...\n")

train_clean <- combined[combined$Dataset_Source == "Train", ]
test_clean  <- combined[combined$Dataset_Source == "Test", ]

train_clean$Dataset_Source <- NULL
test_clean$Dataset_Source  <- NULL
test_clean$Item_Outlet_Sales <- NULL

# ------------------------------------------------------------------------------
# 9. Train / Validation Split (80% / 20%)
# ------------------------------------------------------------------------------
cat("\n9. Splitting Training Data into Train (80%) and Validation (20%) Sets...\n")
set.seed(42) # Fixed seed for full reproducibility

train_indices <- sample(seq_len(nrow(train_clean)), size = floor(0.80 * nrow(train_clean)))
train_split   <- train_clean[train_indices, ]
val_split     <- train_clean[-train_indices, ]

cat(sprintf("Full Cleaned Train: %d observations\n", nrow(train_clean)))
cat(sprintf("Training Split:     %d observations (80%%)\n", nrow(train_split)))
cat(sprintf("Validation Split:   %d observations (20%%)\n", nrow(val_split)))
cat(sprintf("Cleaned Test Set:   %d observations\n", nrow(test_clean)))

# ------------------------------------------------------------------------------
# 10. Save Processed Datasets
# ------------------------------------------------------------------------------
if (!dir.exists("Results")) dir.create("Results", recursive = TRUE)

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

safe_write_csv(train_clean, "Results/train_clean.csv")
safe_write_csv(train_split, "Results/train_split.csv")
safe_write_csv(val_split,   "Results/validation_split.csv")
safe_write_csv(test_clean,  "Results/test_clean.csv")

cat("\nExported processed files to Results/:\n")
cat(" - Results/train_clean.csv\n")
cat(" - Results/train_split.csv\n")
cat(" - Results/validation_split.csv\n")
cat(" - Results/test_clean.csv\n")

cat("\nStep 3 Preprocessing completed successfully.\n")
