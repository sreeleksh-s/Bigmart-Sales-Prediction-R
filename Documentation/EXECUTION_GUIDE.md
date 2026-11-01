# Big Mart Sales Prediction: Execution & Replication Guide

This guide details the step-by-step instructions for running, replicating, and modifying the Big Mart Sales Prediction project in either **RStudio** or via the **Command-Line Interface (CLI)**.

---

## 1. Prerequisites & Environment

- **R Version:** R $\ge 4.0.0$ (Tested and verified on R version 4.6.1 ucrt).
- **Required Packages:**
  - `randomForest` (Ensemble machine learning algorithm)
  - `ggplot2` (Data visualization)
  - `dplyr` (Data manipulation)
  - `corrplot` (Correlation matrix visualization)
  - `Metrics` (Statistical evaluation metrics)
  - `gridExtra` (Multi-panel visual arrangement)
- **Operating System:** Platform independent (Windows, macOS, Linux).

---

## 2. Quick Start: One-Command Execution

The easiest way to execute the entire pipeline from end to end is using the master orchestrator `main.R`.

### Via Terminal / PowerShell:
```powershell
# Navigate to the project root directory
cd "path/to/BigMart_Sales_Prediction"

# Run the master pipeline orchestrator
Rscript main.R
```

### Via R / RStudio:
```r
# Open BigMart_Sales_Prediction.Rproj in RStudio, then run:
source("main.R")
```

The pipeline will execute all 5 stages sequentially and print progress and execution time to the console:
- **Stage 1 (0.5s):** Data Inspection & Integrity Audit (`R_Scripts/01_data_inspection.R`)
- **Stage 2 (9.5s):** Exploratory Data Analysis & Visualizations (`R_Scripts/02_exploratory_data_analysis.R`)
- **Stage 3 (1.8s):** Preprocessing, Imputation, Engineering & 80/20 Split (`R_Scripts/03_data_preprocessing.R`)
- **Stage 4 (82.7s):** Multiple Linear Regression & Random Forest Training (`R_Scripts/04_model_training_and_evaluation.R`)
- **Stage 5 (4.2s):** Test Set Predictions & Deliverable Export (`R_Scripts/05_generate_predictions.R`)

Total runtime: **~98 seconds**.

---

## 3. Modular Step-by-Step Execution

If you prefer to inspect, execute, or debug individual pipeline components step by step:

### Step 0: Package Setup
Ensure all required packages are present:
```bash
Rscript install_packages.R
```

### Step 1: Data Inspection
Inspect the raw training (`train.csv`) and testing (`test.csv`) datasets:
```bash
Rscript R_Scripts/01_data_inspection.R
```
*Output:* `Results/data_inspection_report.txt`

### Step 2: Exploratory Data Analysis
Generate all EDA graphs:
```bash
Rscript R_Scripts/02_exploratory_data_analysis.R
```
*Outputs:* High-resolution plots saved to `Graphs/01_...` through `Graphs/07_...`.

### Step 3: Data Cleaning, Imputation & Feature Engineering
Clean inconsistent fat labels, impute weights, fix 0.000 visibility, impute outlet sizes, generate features, and split the training data (80% train / 20% validation):
```bash
Rscript R_Scripts/03_data_preprocessing.R
```
*Outputs:*
- `Results/train_clean.csv`
- `Results/train_split.csv`
- `Results/validation_split.csv`
- `Results/test_clean.csv`

### Step 4: Model Training, Validation & Evaluation
Train Multiple Linear Regression and Random Forest models on `train_split.csv`, evaluate on `validation_split.csv`, compare metrics, and select champion:
```bash
Rscript R_Scripts/04_model_training_and_evaluation.R
```
*Outputs:*
- `Graphs/08_model_performance_comparison.png`
- `Graphs/09_actual_vs_predicted_sales.png`
- `Graphs/10_random_forest_feature_importance.png`
- `Results/model_evaluation_metrics.csv`
- `Results/model_evaluation_summary.txt`
- `Results/champion_model.rds`

### Step 5: Test Set Predictions
Generate predictions for all 5,681 test items using the champion Random Forest model:
```bash
Rscript R_Scripts/05_generate_predictions.R
```
*Outputs:*
- `Results/final_sales_predictions.csv` (Competition-format submission file)
- `Results/test_predictions_detailed.csv` (All test features + predicted sales)
- `Graphs/11_test_sales_prediction_distribution.png`
- `Results/prediction_summary.txt`

---

## 4. Key Deliverable Locations

- **Final Predictions:** `Results/final_sales_predictions.csv`
- **Visualizations:** `Graphs/*.png`
- **Metrics Table:** `Results/model_evaluation_metrics.csv`
- **Audit Findings:** `Documentation/PROJECT_AUDIT_REPORT.md`
- **Variable Definitions:** `Documentation/DATA_DICTIONARY.md`
