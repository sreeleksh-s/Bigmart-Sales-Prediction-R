# ==============================================================================
# Script: 02_exploratory_data_analysis.R
# Purpose: Perform comprehensive exploratory data analysis (EDA) and generate
#          publication-quality visualizations saved to the Graphs/ directory.
# ==============================================================================

if (dir.exists("r_library")) {
  .libPaths(c(normalizePath("r_library", winslash = "/"), .libPaths()))
}

suppressPackageStartupMessages({
  library(ggplot2)
  library(dplyr)
  library(gridExtra)
  library(corrplot)
})

cat("===============================================================\n")
cat(" Step 2: Exploratory Data Analysis & Visualization\n")
cat("===============================================================\n\n")

# Ensure Graphs directory exists
graphs_dir <- "Graphs"
if (!dir.exists(graphs_dir)) dir.create(graphs_dir, recursive = TRUE)

# Load training data
train_path <- if (file.exists("Dataset/train.csv")) "Dataset/train.csv" else "Dataset/train_v9rqX0R.csv"
train <- read.csv(train_path, stringsAsFactors = FALSE)

# Clean Item_Fat_Content temporarily for EDA display
train$Item_Fat_Clean <- train$Item_Fat_Content
train$Item_Fat_Clean[train$Item_Fat_Clean %in% c("LF", "low fat")] <- "Low Fat"
train$Item_Fat_Clean[train$Item_Fat_Clean == "reg"]                <- "Regular"

# Calculate summary stats for annotations
mean_sales   <- mean(train$Item_Outlet_Sales, na.rm = TRUE)
median_sales <- median(train$Item_Outlet_Sales, na.rm = TRUE)

# Custom professional theme
theme_bigmart <- function() {
  theme_minimal(base_size = 12) +
    theme(
      plot.title = element_text(face = "bold", size = 14, color = "#1A365D", hjust = 0),
      plot.subtitle = element_text(size = 10, color = "#4A5568", margin = margin(b = 10)),
      plot.caption = element_text(size = 8, color = "#718096", hjust = 1),
      axis.title = element_text(face = "bold", size = 11, color = "#2D3748"),
      axis.text = element_text(color = "#4A5568"),
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(color = "#E2E8F0", linewidth = 0.5),
      legend.position = "right",
      legend.title = element_text(face = "bold", size = 10)
    )
}

# ------------------------------------------------------------------------------
# Graph 1: Sales Distribution Histogram
# ------------------------------------------------------------------------------
cat("Generating Graph 1: Sales Distribution Histogram...\n")

p1 <- ggplot(train, aes(x = Item_Outlet_Sales)) +
  geom_histogram(aes(y = after_stat(density)), bins = 40, fill = "#3182CE", color = "#2B6CB0", alpha = 0.75) +
  geom_density(color = "#C53030", linewidth = 1.1) +
  geom_vline(xintercept = mean_sales, color = "#DD6B20", linetype = "dashed", linewidth = 1) +
  geom_vline(xintercept = median_sales, color = "#38A169", linetype = "dotted", linewidth = 1) +
  annotate("text", x = mean_sales + 1200, y = 0.00035,
           label = sprintf("Mean: $%.2f", mean_sales), color = "#DD6B20", fontface = "bold", size = 3.8) +
  annotate("text", x = median_sales - 900, y = 0.00038,
           label = sprintf("Median: $%.2f", median_sales), color = "#38A169", fontface = "bold", size = 3.8) +
  labs(
    title = "Distribution of Big Mart Product Sales",
    subtitle = "Right-skewed target variable (Item_Outlet_Sales) showing density and central tendency",
    x = "Item Outlet Sales ($)",
    y = "Density",
    caption = "Source: Big Mart Sales Dataset | R ggplot2"
  ) +
  theme_bigmart()

ggsave(file.path(graphs_dir, "01_sales_distribution_histogram.png"), p1, width = 9, height = 6, dpi = 300)

# ------------------------------------------------------------------------------
# Graph 2: Average Sales by Item Type
# ------------------------------------------------------------------------------
cat("Generating Graph 2: Average Sales by Item Type...\n")

item_sales_summary <- train %>%
  group_by(Item_Type) %>%
  summarise(
    Avg_Sales = mean(Item_Outlet_Sales, na.rm = TRUE),
    SE = sd(Item_Outlet_Sales, na.rm = TRUE) / sqrt(n()),
    Count = n()
  ) %>%
  arrange(desc(Avg_Sales))

p2 <- ggplot(item_sales_summary, aes(x = reorder(Item_Type, Avg_Sales), y = Avg_Sales)) +
  geom_bar(stat = "identity", fill = "#4299E1", color = "#2B6CB0", width = 0.72) +
  geom_errorbar(aes(ymin = Avg_Sales - SE, ymax = Avg_Sales + SE), width = 0.25, color = "#2D3748") +
  geom_text(aes(label = sprintf("$%.0f", Avg_Sales)), hjust = -0.15, size = 3.3, color = "#1A202C", fontface = "bold") +
  coord_flip() +
  scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
  labs(
    title = "Average Product Sales by Item Category",
    subtitle = "Ranked descending with standard error bars across 16 product types",
    x = "Item Category",
    y = "Average Outlet Sales ($)",
    caption = "Source: Big Mart Sales Dataset"
  ) +
  theme_bigmart()

ggsave(file.path(graphs_dir, "02_avg_sales_by_item_type.png"), p2, width = 10, height = 7, dpi = 300)

# ------------------------------------------------------------------------------
# Graph 3: Average Sales by Outlet Type
# ------------------------------------------------------------------------------
cat("Generating Graph 3: Average Sales by Outlet Type...\n")

outlet_sales_summary <- train %>%
  group_by(Outlet_Type) %>%
  summarise(
    Avg_Sales = mean(Item_Outlet_Sales, na.rm = TRUE),
    Total_Sales = sum(Item_Outlet_Sales, na.rm = TRUE),
    Count = n()
  ) %>%
  arrange(desc(Avg_Sales))

outlet_colors <- c(
  "Grocery Store"       = "#E53E3E",
  "Supermarket Type1"   = "#3182CE",
  "Supermarket Type2"   = "#38A169",
  "Supermarket Type3"   = "#805AD5"
)

p3 <- ggplot(outlet_sales_summary, aes(x = reorder(Outlet_Type, Avg_Sales), y = Avg_Sales, fill = Outlet_Type)) +
  geom_bar(stat = "identity", width = 0.65, show.legend = FALSE) +
  geom_text(aes(label = sprintf("$%.2f\n(n = %d)", Avg_Sales, Count)),
            vjust = -0.3, size = 3.6, fontface = "bold", color = "#1A202C") +
  scale_fill_manual(values = outlet_colors) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
  labs(
    title = "Average Sales Performance by Outlet Store Format",
    subtitle = "Supermarket Type 3 demonstrates significantly superior revenue generation per item",
    x = "Outlet Format Type",
    y = "Average Sales ($)",
    caption = "Source: Big Mart Sales Dataset"
  ) +
  theme_bigmart()

ggsave(file.path(graphs_dir, "03_avg_sales_by_outlet_type.png"), p3, width = 9, height = 6, dpi = 300)

# ------------------------------------------------------------------------------
# Graph 4: Item Visibility Analysis
# ------------------------------------------------------------------------------
cat("Generating Graph 4: Item Visibility Analysis...\n")

zero_vis_train <- sum(train$Item_Visibility == 0)

p4a <- ggplot(train, aes(x = Item_Visibility)) +
  geom_histogram(bins = 35, fill = "#805AD5", color = "#6B46C1", alpha = 0.8) +
  geom_vline(xintercept = 0, color = "#E53E3E", linetype = "dashed", linewidth = 1) +
  annotate("text", x = 0.04, y = 1400, label = sprintf("Zero Visibility: %d items", zero_vis_train),
           color = "#E53E3E", fontface = "bold", size = 3.5, hjust = 0) +
  labs(
    title = "A: Visibility Distribution & Zero Artifacts",
    x = "Item Visibility Ratio",
    y = "Count"
  ) +
  theme_bigmart()

p4b <- ggplot(train[train$Item_Visibility > 0, ], aes(x = Item_Visibility, y = Item_Outlet_Sales)) +
  geom_point(alpha = 0.25, color = "#4A5568", size = 1.2) +
  geom_smooth(method = "gam", formula = y ~ s(x, bs = "cs"), color = "#D69E2E", linewidth = 1.2, se = TRUE) +
  labs(
    title = "B: Item Visibility vs. Outlet Sales (Non-Zero)",
    subtitle = "High visibility items do not necessarily yield higher total sales",
    x = "Item Visibility",
    y = "Item Outlet Sales ($)"
  ) +
  theme_bigmart()

p4 <- gridExtra::grid.arrange(p4a, p4b, ncol = 2,
  top = grid::textGrob("Item Visibility Diagnostic and Sales Relationship",
                       gp = grid::gpar(fontsize = 15, fontface = "bold", col = "#1A365D")))

ggsave(file.path(graphs_dir, "04_item_visibility_analysis.png"), p4, width = 12, height = 6, dpi = 300)

# ------------------------------------------------------------------------------
# Graph 5: Item MRP versus Sales
# ------------------------------------------------------------------------------
cat("Generating Graph 5: Item MRP versus Sales...\n")

p5 <- ggplot(train, aes(x = Item_MRP, y = Item_Outlet_Sales, color = Outlet_Type)) +
  geom_point(alpha = 0.35, size = 1.5) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE, linewidth = 1) +
  scale_color_manual(values = outlet_colors) +
  scale_x_continuous(breaks = seq(25, 275, 25)) +
  labs(
    title = "Item MRP versus Outlet Sales across Store Types",
    subtitle = "Clear positive linear correlation across all outlet tiers; noticeable discrete MRP price bands",
    x = "Item Maximum Retail Price (MRP in $)",
    y = "Item Outlet Sales ($)",
    color = "Outlet Type",
    caption = "Source: Big Mart Sales Dataset"
  ) +
  theme_bigmart() +
  theme(legend.position = "bottom")

ggsave(file.path(graphs_dir, "05_item_mrp_vs_sales.png"), p5, width = 10, height = 7, dpi = 300)

# ------------------------------------------------------------------------------
# Graph 6: Numerical Correlation Matrix Heatmap
# ------------------------------------------------------------------------------
cat("Generating Graph 6: Numerical Correlation Matrix Heatmap...\n")

num_df <- train[, c("Item_Weight", "Item_Visibility", "Item_MRP", "Outlet_Establishment_Year", "Item_Outlet_Sales")]
names(num_df) <- c("Weight", "Visibility", "MRP", "Est_Year", "Sales")

# Impute NA weight with median just for correlation visualization
num_df$Weight[is.na(num_df$Weight)] <- median(num_df$Weight, na.rm = TRUE)
cor_mat <- cor(num_df)

png(file.path(graphs_dir, "06_correlation_matrix.png"), width = 2400, height = 2400, res = 300)
corrplot(
  cor_mat,
  method = "color",
  type = "upper",
  addCoef.col = "black",
  tl.col = "#1A365D",
  tl.srt = 45,
  col = colorRampPalette(c("#E53E3E", "#FFFFFF", "#3182CE"))(200),
  title = "Correlation Heatmap: Big Mart Numerical Variables",
  mar = c(0, 0, 2, 0),
  cl.pos = "r"
)
dev.off()

# ------------------------------------------------------------------------------
# Graph 7: Sales by Outlet Location Tier
# ------------------------------------------------------------------------------
cat("Generating Graph 7: Sales Distribution by Location Tier...\n")

p7 <- ggplot(train, aes(x = Outlet_Location_Type, y = Item_Outlet_Sales, fill = Outlet_Location_Type)) +
  geom_boxplot(alpha = 0.75, outlier.size = 1, outlier.alpha = 0.25) +
  stat_summary(fun = mean, geom = "point", shape = 23, size = 3, fill = "white", color = "black") +
  scale_fill_brewer(palette = "Blues") +
  labs(
    title = "Product Sales Distribution Across City Location Tiers",
    subtitle = "Diamonds represent mean sales; horizontal lines represent median sales",
    x = "Outlet Location Type",
    y = "Item Outlet Sales ($)",
    fill = "Location Tier",
    caption = "Source: Big Mart Sales Dataset"
  ) +
  theme_bigmart()

ggsave(file.path(graphs_dir, "07_sales_by_outlet_location.png"), p7, width = 9, height = 6, dpi = 300)

cat("\nStep 2 Exploratory Data Analysis completed. All graphs saved to Graphs/.\n")
