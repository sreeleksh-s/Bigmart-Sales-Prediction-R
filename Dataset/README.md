# Dataset — Big Mart Sales Prediction

## ⚠️ Dataset Not Included in This Repository

The raw dataset CSV files (`train.csv` and `test.csv`) are **not committed** to this repository because they originate from an Analytics Vidhya competition and are not licensed for direct redistribution in public repositories.

---

## 📥 How to Obtain the Dataset

**Source:** Analytics Vidhya — Practice Problem: Big Mart Sales Prediction III

**Download URL:**  
👉 https://datahack.analyticsvidhya.com/contest/practice-problem-big-mart-sales-iii/

**Steps:**
1. Create a free account on [Analytics Vidhya](https://www.analyticsvidhya.com/).
2. Visit the competition page linked above.
3. Accept the terms and conditions.
4. Download `train.csv` and `test.csv`.
5. Place both files in this `Dataset/` folder.

---

## 📋 Dataset Overview

| Property | Train Set | Test Set |
|---|---|---|
| Rows | 8,523 | 5,681 |
| Columns | 12 | 11 |
| Target Variable | `Item_Outlet_Sales` | *(to predict)* |

---

## 🏷️ Feature Descriptions

| Column | Type | Description |
|---|---|---|
| `Item_Identifier` | Categorical | Unique product ID |
| `Item_Weight` | Numeric | Weight of the product |
| `Item_Fat_Content` | Categorical | Low Fat / Regular |
| `Item_Visibility` | Numeric | % of display area allocated to the item |
| `Item_Type` | Categorical | Category of the product (e.g., Dairy, Frozen Foods) |
| `Item_MRP` | Numeric | Maximum Retail Price of the product |
| `Outlet_Identifier` | Categorical | Unique store ID |
| `Outlet_Establishment_Year` | Numeric | Year the store was established |
| `Outlet_Size` | Categorical | Store size (Small / Medium / High) |
| `Outlet_Location_Type` | Categorical | Tier 1 / Tier 2 / Tier 3 city |
| `Outlet_Type` | Categorical | Grocery Store / Supermarket Type 1/2/3 |
| `Item_Outlet_Sales` | Numeric | **Target** — sales of the item in the outlet |

---

## 📜 Data License

This dataset belongs to Analytics Vidhya and is subject to their  
[Terms and Conditions](https://www.analyticsvidhya.com/terms-of-use/).  
It is provided for educational and competition purposes only.
