suppressPackageStartupMessages({
  library(readr)
  library(tidyverse)
  library(vars)
})

args <- commandArgs(trailingOnly = TRUE)
modality <- if (length(args) >= 1) args[[1]] else "situation"

feature_sets <- list(
  situation = c("new_deaths", "reproduction_rate"),
  genomics = c("mCnt_mean", "smCnt_mean", "mCnt_sd", "smCnt_sd"),
  policy = c(
    "GovernmentResponseIndex_Average", "ContainmentHealthIndex_Average",
    "EconomicSupportIndex", "StringencyIndex_Average"
  ),
  socialmedia = c(
    "tweet_count_scaled", "tweet_anger_intensity", "tweet_sadness_intensity",
    "tweet_happy_intensity", "tweet_fear_intensity"
  ),
  mobility = c("residential", "workplaces", "retail_and_recreation")
)

if (!modality %in% names(feature_sets)) {
  stop("Unknown modality: ", modality)
}

power_set <- function(features) {
  lapply(seq_len(2^length(features) - 1), function(index) {
    included <- as.logical(intToBits(index)[seq_along(features)])
    features[included]
  })
}

data <- read_csv(
  "data/processed/master_dataset.csv",
  col_types = cols(Day = col_date(format = "%Y-%m-%d")),
  show_col_types = FALSE
)
cv_dates <- read_csv("data/processed/cv_dates.csv", show_col_types = FALSE) |>
  transmute(split = ...1, end_date = as.Date(end_dates, format = "%d/%m/%y"))

forecast_dir <- "data/generated/cv_forecasts_VAR"
actual_dir <- "data/generated/cv_true_casecounts"
hyperparameter_dir <- "data/generated/hyperparameters_VAR"
dir.create(forecast_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(actual_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(hyperparameter_dir, recursive = TRUE, showWarnings = FALSE)

features <- feature_sets[[modality]]
subsets <- power_set(features)
entities <- unique(data$Entity)
last_cv_date <- max(cv_dates$end_date)

rw <- data |>
  filter(Day <= last_cv_date) |>
  arrange(Entity, Day) |>
  group_by(Entity) |>
  summarise(mean_epsRW = mean(abs(new_cases - lag(new_cases)), na.rm = TRUE))
write_csv(rw, "data/generated/rw_train.csv")

hyperparameters <- list()
for (entity in entities) {
  entity_dir <- file.path(forecast_dir, entity, modality)
  actual_entity_dir <- file.path(actual_dir, entity)
  dir.create(entity_dir, recursive = TRUE, showWarnings = FALSE)
  dir.create(actual_entity_dir, recursive = TRUE, showWarnings = FALSE)

  for (split_index in seq_len(nrow(cv_dates))) {
    end_date <- cv_dates$end_date[[split_index]]
    actual <- data |>
      filter(Entity == entity, Day > end_date, Day <= end_date + 14) |>
      transmute(h = row_number(), new_cases)
    write_csv(actual, file.path(actual_entity_dir, sprintf("split_%d.csv", split_index)))
  }

  for (partition in seq_along(subsets)) {
    variables <- c("new_cases", subsets[[partition]])
    selection_data <- data |>
      filter(Entity == entity, Day <= last_cv_date) |>
      select(all_of(variables)) |>
      drop_na()
    selection <- VARselect(selection_data, lag.max = 7, type = "const", season = 7)
    lag <- unname(selection$selection[["SC(n)"]])
    ic <- selection$criteria["SC(n)", ]

    hyperparameters[[length(hyperparameters) + 1]] <- tibble(
      Entity = entity,
      FeatPowSetIndex = partition,
      K = length(variables),
      P = lag,
      total_vars = length(variables)^2 * lag + length(variables),
      !!!setNames(as.list(ic), paste0("IC_Val_", seq_along(ic))),
      skip = any(is.infinite(ic))
    )

    if (any(is.infinite(ic))) next

    for (split_index in seq_len(nrow(cv_dates))) {
      training <- data |>
        filter(Entity == entity, Day <= cv_dates$end_date[[split_index]]) |>
        select(all_of(variables)) |>
        drop_na()
      fit <- VAR(training, p = lag, type = "const")
      forecast <- predict(fit, n.ahead = 14)$fcst$new_cases
      write.csv(
        forecast,
        file.path(entity_dir, sprintf("partition_%d_split_%d.csv",
                                      partition, split_index))
      )
    }
  }
}

write_csv(
  bind_rows(hyperparameters),
  file.path(hyperparameter_dir, paste0(modality, "_hyperparameters.csv"))
)
