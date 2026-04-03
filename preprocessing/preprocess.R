# ===============================
# preprocessing.R
# Preprocessing ERA5 CSV for cyclone prediction
# ===============================

# Load necessary libraries
library(dplyr)
library(readr)
library(tidyr)

# -------------------------------
# 1. Read the raw ERA5 CSV
# -------------------------------
raw_file <- "E:/cyclone/data/raw/indian_era5.csv"
era5 <- read_csv(raw_file)

# -------------------------------
# 2. Inspect missing values
# -------------------------------
print(summary(era5))

# Fill missing values: use column mean for numeric columns
era5_clean <- era5 %>%
  mutate(across(where(is.numeric), ~ ifelse(is.na(.), mean(., na.rm = TRUE), .)))

# -------------------------------
# 3. Keep only relevant columns for cyclone prediction
# -------------------------------
# Columns used in ERA5 cyclone papers:
# winds, temp, humidity, surface fluxes, convective indices, pressures, radiation
keep_cols <- c(
  "date", "latitude", "longitude",     # for reference
  "tp", "slhf", "sshf", "ssrd", "tsr",
  "u10", "v10", "u100", "v100",
  "t2m", "d2m", "tcc",
  "msl", "sp", "sst", "cape",
  "avg_ie", "avg_pevr", "avg_slhtf", "avg_snswrf",
  "avg_ishf", "avg_tnswrf", "avg_tprate"
)

era5_clean <- era5_clean %>% select(all_of(keep_cols))

# -------------------------------
# 4. Standardize numeric features (except date/lat/lon)
# -------------------------------
num_cols <- setdiff(names(era5_clean), c("date", "latitude", "longitude"))

era5_clean <- era5_clean %>%
  mutate(across(all_of(num_cols), ~ scale(.) %>% as.vector()))

# -------------------------------
# 5. Save cleaned CSV
# -------------------------------
clean_file <- "E:/cyclone/data/cleaned/final_era5.csv"

# Create folder if it doesn't exist
if (!dir.exists(dirname(clean_file))) {
  dir.create(dirname(clean_file), recursive = TRUE)
}

write_csv(era5_clean, clean_file)
cat("✅ Preprocessing complete! Cleaned data saved at:", clean_file, "\n")