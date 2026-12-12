<div align="center">

# 🛒 Big Mart Sales Prediction

### End-to-End Retail Sales Prediction Using R and Machine Learning

![R Version](https://img.shields.io/badge/R-4.6.1-276DC3?style=flat-square&logo=r&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)
![Champion Model](https://img.shields.io/badge/Champion%20Model-Random%20Forest-orange?style=flat-square)
![Predictions](https://img.shields.io/badge/Predictions-5%2C681%20items-blue?style=flat-square)
![Status](https://img.shields.io/badge/Status-Complete-brightgreen?style=flat-square)

</div>

---

## 📋 Table of Contents

1. [Project Overview](#-project-overview)
2. [Problem Statement](#-problem-statement)
3. [Project Objectives](#-project-objectives)
4. [Dataset Description](#-dataset-description)
5. [Technologies & Tools](#-technologies--tools)
6. [Machine Learning Algorithms](#-machine-learning-algorithms)
7. [Project Workflow](#-project-workflow)
8. [Exploratory Data Analysis](#-exploratory-data-analysis)
9. [Data Preprocessing](#-data-preprocessing)
10. [Visualizations](#-visualizations)
11. [Model Evaluation & Comparison](#-model-evaluation--comparison)
12. [Prediction Results](#-prediction-results)
13. [Installation & Dependencies](#-installation--dependencies)
14. [How to Run the Project](#-how-to-run-the-project)
15. [Project Structure](#-project-structure)
16. [Limitations](#-limitations)
17. [Future Improvements](#-future-improvements)
18. [Author](#-author)

---

## 🔍 Project Overview

Big Mart is a retail chain with **10 stores** across multiple cities, selling **1,559 unique products**.
This project builds a complete, end-to-end machine learning pipeline in **R** to predict the sales
(`Item_Outlet_Sales`) of each product in each store using historical sales data.

The pipeline covers the full data science lifecycle: data ingestion, exploratory analysis,
preprocessing, feature engineering, model training, evaluation, and prediction export —
all implemented in modular, reproducible R scripts.

---

## ❓ Problem Statement

Retail chains struggle to forecast product-level sales across outlets of varying sizes, types, and
locations. Inaccurate sales forecasts lead to overstocking, understocking, and inefficient resource
allocation.

**Goal:** Build a predictive model that accurately estimates `Item_Outlet_Sales` for 5,681 product–outlet
combinations in the test set, using patterns learned from 8,523 historical records.

---

## 🎯 Project Objectives

- Analyse the Big Mart sales dataset to surface key revenue drivers.
- Handle missing values and inconsistent categorical labels robustly.
- Engineer meaningful features from raw columns.
- Train, evaluate, and compare multiple ML models without data leakage.
- Generate actionable, submission-ready sales predictions.
- Produce professional visualizations for business storytelling.

---

## 📊 Dataset Description

| Property | Train Set | Test Set |
|---|---|---|
| **Rows** | 8,523 | 5,681 |
| **Columns** | 12 | 11 (no target) |
| **Target Variable** | `Item_Outlet_Sales` | *(to predict)* |
| **Source** | Analytics Vidhya — Big Mart Sales III | |

### Feature Summary

| Feature | Type | Description |
|---|---|---|
| `Item_Identifier` | Categorical | Unique product code |
| `Item_Weight` | Numeric | Product weight (grams) |
| `Item_Fat_Content` | Categorical | Low Fat / Regular |
| `Item_Visibility` | Numeric | % display shelf area assigned |
| `Item_Type` | Categorical | Product category (16 types) |
| `Item_MRP` | Numeric | Maximum retail price |
| `Outlet_Identifier` | Categorical | Store ID (10 outlets) |
| `Outlet_Establishment_Year` | Numeric | Year outlet was founded |
| `Outlet_Size` | Categorical | Small / Medium / High |
| `Outlet_Location_Type` | Categorical | Tier 1 / 2 / 3 city |
| `Outlet_Type` | Categorical | Grocery Store / Supermarket 1–3 |
| `Item_Outlet_Sales` | Numeric | **Target** — item sales in outlet |

> **⚠️ Dataset not included.** See [Dataset/README.md](Dataset/README.md) for download instructions.

---

## 🛠️ Technologies & Tools

| Category | Tool / Package |
|---|---|
| **Language** | R 4.6.1 (ucrt, Windows x64) |
| **IDE** | RStudio |
| **Data Manipulation** | `dplyr` |
| **Visualization** | `ggplot2`, `corrplot`, `gridExtra` |
| **Machine Learning** | `randomForest` |
| **Model Evaluation** | `Metrics` |
| **Version Control** | Git / GitHub |

---

## 🤖 Machine Learning Algorithms

### 1. Multiple Linear Regression
- Baseline interpretable model.
- Label-encoded categorical predictors.
- Trained on 80% of the training data; evaluated on a held-out 20% validation set.

### 2. Random Forest (Champion 🏆)
- Ensemble of **400 decision trees** (`ntree = 400`).
- `mtry = 4` features sampled per split (tuned empirically).
- Captures non-linear relationships and feature interactions.
- Provides native feature importance rankings.

---

## 🔄 Project Workflow

```
Raw Data (train.csv / test.csv)
        │
        ▼
┌─────────────────────────────────┐
│  Stage 1 · Data Inspection      │  01_data_inspection.R
│  Dimensions, dtypes, missings   │
└──────────────┬──────────────────┘
               │
               ▼
┌─────────────────────────────────┐
│  Stage 2 · EDA                  │  02_exploratory_data_analysis.R
│  Distributions, correlations    │
└──────────────┬──────────────────┘
               │
               ▼
┌─────────────────────────────────┐
│  Stage 3 · Preprocessing        │  03_data_preprocessing.R
│  Imputation, encoding, features │
└──────────────┬──────────────────┘
               │
               ▼
┌─────────────────────────────────┐
│  Stage 4 · Model Training       │  04_model_training_and_evaluation.R
│  LR + RF · 80/20 split · RMSE   │
└──────────────┬──────────────────┘
               │
               ▼
┌─────────────────────────────────┐
│  Stage 5 · Predictions          │  05_generate_predictions.R
│  5,681 test predictions → CSV   │
└─────────────────────────────────┘
```

---

## 📈 Exploratory Data Analysis

Key insights discovered during EDA:

| Finding | Detail |
|---|---|
| **Missing values** | `Item_Weight` — 1,463 missing (17.2%); `Outlet_Size` — 2,410 missing (28.3%) |
| **Sales distribution** | Right-skewed; median ≈ \$1,794, max ≈ \$13,087 |
| **Top revenue category** | Starchy Foods and Seafood have highest average sales |
| **Outlet type gap** | Supermarket Type 3 out-sells Grocery Stores by ~5× |
| **MRP–Sales relationship** | Strong positive correlation; higher MRP → higher sales |
| **Zero visibility** | 879 items (10.3%) have 0% display visibility — data anomaly corrected |
| **Fat content inconsistency** | "LF", "low fat", "Low Fat" all standardised to two canonical labels |

---

## 🔧 Data Preprocessing

| Step | Method |
|---|---|
| **Missing `Item_Weight`** | Imputed with the median weight of the same `Item_Identifier` across all stores |
| **Missing `Outlet_Size`** | Imputed using the mode of the `Outlet_Type` group |
| **Fat content standardisation** | Mapped `{LF, low fat}` → `Low Fat`; `{reg}` → `Regular` |
| **Zero visibility correction** | Replaced 0% with the median visibility of the same item type |
| **Feature: `Outlet_Age`** | Derived as `2013 − Outlet_Establishment_Year` |
| **Feature: `Item_Category`** | Extracted from first two characters of `Item_Identifier` (FD / DR / NC) |
| **Feature: `Price_per_Unit_Weight`** | `Item_MRP / Item_Weight` |
| **Categorical encoding** | Label encoding for all factor variables before model training |
| **Validation split** | Stratified 80/20 split; preprocessing fit on train only (no leakage) |

---

## 📊 Visualizations

All graphs are saved at **300 DPI** in the `Graphs/` directory.

### Sales Distribution
![Sales Distribution Histogram](Graphs/01_sales_distribution_histogram.png)

### Average Sales by Item Type
![Average Sales by Item Type](Graphs/02_avg_sales_by_item_type.png)

### Average Sales by Outlet Type
![Average Sales by Outlet Type](Graphs/03_avg_sales_by_outlet_type.png)

### Item Visibility Analysis
![Item Visibility Analysis](Graphs/04_item_visibility_analysis.png)

### Item MRP vs Sales
![Item MRP vs Sales](Graphs/05_item_mrp_vs_sales.png)

### Correlation Matrix
![Correlation Matrix](Graphs/06_correlation_matrix.png)

### Sales by Outlet Location Type
![Sales by Outlet Location](Graphs/07_sales_by_outlet_location.png)

### Model Performance Comparison
![Model Performance Comparison](Graphs/08_model_performance_comparison.png)

### Actual vs Predicted Sales
![Actual vs Predicted Sales](Graphs/09_actual_vs_predicted_sales.png)

### Random Forest Feature Importance
![Feature Importance](Graphs/10_random_forest_feature_importance.png)

### Test Set Prediction Distribution
![Test Predictions Distribution](Graphs/11_test_sales_prediction_distribution.png)

---

## 📉 Model Evaluation & Comparison

Models were trained on **80%** of the labelled data and evaluated on a **held-out 20% validation set**.

### Validation Performance

| Model | RMSE (\$) | MAE (\$) | R² | MAPE |
|---|---|---|---|---|
| Linear Regression | 1,097.10 | 783.13 | 57.62% | 66.75% |
| **Random Forest** 🏆 | **1,085.76** | **757.40** | **58.49%** | **56.06%** |

### Full Results (Training + Validation)

| Model | Dataset | RMSE (\$) | MAE (\$) | R² | MAPE |
|---|---|---|---|---|---|
| Linear Regression | Train (80%) | 1,113.18 | 809.89 | 57.70% | 69.13% |
| Linear Regression | Validation (20%) | 1,097.10 | 783.13 | 57.62% | 66.75% |
| Random Forest | Train (80%) | 522.30 | 362.01 | 90.69% | 26.43% |
| **Random Forest** 🏆 | **Validation (20%)** | **1,085.76** | **757.40** | **58.49%** | **56.06%** |

### 🏆 Champion: Random Forest
Selected for lowest validation RMSE (**\$1,085.76**) and highest validation R² (**58.49%**).

> **Note:** The Random Forest shows a large gap between train R² (90.69%) and validation R² (58.49%),
> indicating moderate overfitting. This is a known limitation addressed in the [Future Improvements](#-future-improvements) section.

### Top 5 Predictive Features (Random Forest)

| Rank | Feature | Importance |
|---|---|---|
| 1 | `Item_MRP` | Highest |
| 2 | `Outlet_Type` | High |
| 3 | `Outlet_Age` | Medium |
| 4 | `Item_Visibility` | Medium |
| 5 | `Item_Weight` | Lower |

---

## 🎯 Prediction Results

The champion Random Forest model generated predictions for all **5,681 test observations**.

### Prediction Summary Statistics

| Statistic | Train Actual Sales | Test Predicted Sales |
|---|---|---|
| **Min** | \$33.29 | \$74.06 |
| **Q1 (25%)** | \$834.25 | \$1,108.60 |
| **Median** | \$1,794.33 | \$2,121.60 |
| **Mean** | \$2,181.29 | \$2,191.05 |
| **Q3 (75%)** | \$3,101.30 | \$3,034.25 |
| **Max** | \$13,086.96 | \$7,258.41 |
| **Std Dev** | \$1,706.50 | \$1,333.70 |

> The predicted mean (\$2,191.05) is within **0.4%** of the actual training mean (\$2,181.29),
> confirming the model generalises well to unseen data.

**Output file:** `Results/final_sales_predictions.csv`

---

## 📦 Installation & Dependencies

### Prerequisites
- [R 4.0+](https://cran.r-project.org/) installed
- [RStudio](https://posit.co/download/rstudio-desktop/) (recommended, optional)

### Install Required Packages

Open a terminal in the project root and run:

```bash
Rscript install_packages.R
```

This installs all required packages:

```r
install.packages(c(
  "dplyr",
  "ggplot2",
  "corrplot",
  "randomForest",
  "Metrics",
  "gridExtra"
))
```

> **Tip:** The project uses a local `r_library/` folder by default (configured in `.Rprofile`).
> This keeps your system R library untouched and makes the project self-contained.

---

## ▶️ How to Run the Project

### Option 1 — Run the Complete Pipeline (Recommended)

```bash
Rscript main.R
```

This runs all 5 stages sequentially in ~100 seconds on a standard laptop.

### Option 2 — Run Individual Stages

```bash
Rscript R_Scripts/01_data_inspection.R
Rscript R_Scripts/02_exploratory_data_analysis.R
Rscript R_Scripts/03_data_preprocessing.R
Rscript R_Scripts/04_model_training_and_evaluation.R
Rscript R_Scripts/05_generate_predictions.R
```

### Option 3 — Run in RStudio

1. Open `BigMart_Sales_Prediction.Rproj` in RStudio.
2. Open `main.R`.
3. Click **Source** or press `Ctrl+Shift+S`.

### Expected Outputs

| Output | Location |
|---|---|
| Sales distribution graph | `Graphs/01_sales_distribution_histogram.png` |
| *(+ 10 more graphs)* | `Graphs/` |
| Data inspection report | `Results/data_inspection_report.txt` |
| Model evaluation metrics | `Results/model_evaluation_metrics.csv` |
| Model evaluation summary | `Results/model_evaluation_summary.txt` |
| **Final predictions** | `Results/final_sales_predictions.csv` |
| Trained models | `Results/*.rds` |

---

## 📁 Project Structure

```
BigMart_Sales_Prediction/
│
├── Dataset/
│   ├── README.md                   # Download instructions for datasets
│   ├── train.csv                   # Training data (8,523 rows) [not tracked in git]
│   └── test.csv                    # Test data (5,681 rows)     [not tracked in git]
│
├── R_Scripts/
│   ├── 01_data_inspection.R        # Stage 1: Load & inspect data
│   ├── 02_exploratory_data_analysis.R  # Stage 2: EDA & visualizations
│   ├── 03_data_preprocessing.R     # Stage 3: Cleaning & feature engineering
│   ├── 04_model_training_and_evaluation.R  # Stage 4: Train LR & RF, evaluate
│   └── 05_generate_predictions.R   # Stage 5: Generate & export test predictions
│
├── Graphs/
│   ├── 01_sales_distribution_histogram.png
│   ├── 02_avg_sales_by_item_type.png
│   ├── 03_avg_sales_by_outlet_type.png
│   ├── 04_item_visibility_analysis.png
│   ├── 05_item_mrp_vs_sales.png
│   ├── 06_correlation_matrix.png
│   ├── 07_sales_by_outlet_location.png
│   ├── 08_model_performance_comparison.png
│   ├── 09_actual_vs_predicted_sales.png
│   ├── 10_random_forest_feature_importance.png
│   └── 11_test_sales_prediction_distribution.png
│
├── Results/
│   ├── final_sales_predictions.csv     # ✅ 5,681 test predictions
│   ├── model_evaluation_metrics.csv    # RMSE, MAE, R², MAPE for all models
│   ├── model_evaluation_summary.txt    # Human-readable evaluation report
│   ├── prediction_summary.txt          # Prediction distribution statistics
│   ├── data_inspection_report.txt      # Dataset inspection summary
│   ├── champion_model.rds              # Saved champion model (Random Forest)
│   ├── linear_regression_model.rds     # Saved Linear Regression model
│   └── random_forest_model.rds         # Saved Random Forest model
│
├── Documentation/
│   ├── PROJECT_AUDIT_REPORT.md         # Phase 1 audit — PASS verdict
│   ├── DATA_DICTIONARY.md              # Full feature schema and descriptions
│   └── EXECUTION_GUIDE.md              # Step-by-step execution instructions
│
├── main.R                  # Master pipeline orchestrator
├── install_packages.R      # One-command package installer
├── .Rprofile               # Local R library configuration
├── BigMart_Sales_Prediction.Rproj  # RStudio project file
├── .gitignore              # Git exclusions (r_library, raw CSVs, temp files)
├── LICENSE                 # MIT License
└── README.md               # This file
```

---

## ⚠️ Limitations

| Limitation | Description |
|---|---|
| **Random Forest overfitting** | Train R² = 90.69% vs. Validation R² = 58.49% — indicates the model memorises training data; regularisation needed |
| **No time-series modelling** | The dataset does not include date-level sales data; seasonal trends cannot be captured |
| **Static imputation** | Missing values are filled with medians/modes — more sophisticated imputation (e.g., KNN, MICE) could improve accuracy |
| **Limited hyperparameter search** | `ntree` and `mtry` were set manually; systematic grid search was not performed |
| **No cross-validation** | A single 80/20 split was used; k-fold cross-validation would give more stable RMSE estimates |
| **Outlet 10 / 19 anomaly** | Grocery Store outlets (OUT010, OUT019) have drastically lower sales — treated as a feature, not investigated further |

---

## 🚀 Future Improvements

- [ ] **XGBoost / LightGBM** — gradient boosting typically outperforms Random Forest on tabular retail data
- [ ] **Hyperparameter tuning** — systematic grid search or Bayesian optimisation for Random Forest and XGBoost
- [ ] **k-Fold cross-validation** — replace the single 80/20 split with 5- or 10-fold CV for robust RMSE estimates
- [ ] **Advanced imputation** — MICE or KNN imputation for `Item_Weight` and `Outlet_Size`
- [ ] **Feature selection** — LASSO or Recursive Feature Elimination to reduce overfitting
- [ ] **Shiny dashboard** — interactive R Shiny app for exploring predictions and outlet performance
- [ ] **Ensemble / stacking** — combine LR and RF predictions for a blended model
- [ ] **Time-series extension** — incorporate monthly/seasonal trends if date-level data becomes available

---

## 👤 Author

**[Sreelekshmi S]**

- 🌐 GitHub: [sreeleksh-s](https://github.com/sreeleksh-s)
- 💼 LinkedIn: [sreelekshmi-s-0b03543a6](https://linkedin.com/in/sreelekshmi-s-0b03543a6)
- 📧 Email: sreelekshmis7372@gmail.com

---

<div align="center">

⭐ **If you found this project helpful, please give it a star!** ⭐

*Built with ❤️ using R*

</div>
