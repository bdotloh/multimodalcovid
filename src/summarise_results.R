options(stringsAsFactors = FALSE)

forecast_dir <- "data/generated/cv_forecasts_VAR"
actual_dir <- "data/generated/cv_true_casecounts"
hyperparameter_dir <- "data/generated/hyperparameters_VAR"
rw_file <- "data/generated/rw_train.csv"
table_dir <- "results/tables"
figure_dir <- "results/figures"

dir.create(table_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(figure_dir, recursive = TRUE, showWarnings = FALSE)

feature_sets <- list(
  genomics = c(
    "mCnt_mean", "smCnt_mean", "mCnt_sd", "smCnt_sd"
  ),
  mobility = c("residential", "workplaces", "retail_and_recreation"),
  policy = c(
    "GovernmentResponseIndex_Average", "ContainmentHealthIndex_Average",
    "EconomicSupportIndex", "StringencyIndex_Average"
  ),
  situation = c("new_deaths", "reproduction_rate"),
  socialmedia = c(
    "tweet_count_scaled", "tweet_anger_intensity", "tweet_sadness_intensity",
    "tweet_happy_intensity", "tweet_fear_intensity"
  )
)

subset_label <- function(modality, partition) {
  features <- feature_sets[[modality]]
  included <- as.logical(intToBits(partition)[seq_along(features)])
  paste(features[included], collapse = " + ")
}

rw <- read.csv(rw_file, check.names = FALSE)
names(rw) <- c("Entity", "rw_mae")
rw_lookup <- setNames(rw$rw_mae, rw$Entity)

forecast_files <- list.files(
  forecast_dir, pattern = "\\.csv$", recursive = TRUE, full.names = TRUE
)

read_evaluation <- function(path) {
  relative <- sub(paste0("^", forecast_dir, "/"), "", path)
  pieces <- strsplit(relative, "/", fixed = TRUE)[[1]]
  entity <- pieces[[1]]
  modality <- pieces[[2]]
  ids <- regmatches(
    pieces[[3]],
    regexec("partition_([0-9]+)_split_([0-9]+)\\.csv", pieces[[3]])
  )[[1]]
  partition <- as.integer(ids[[2]])
  split <- as.integer(ids[[3]])

  forecast <- read.csv(path, check.names = FALSE)
  actual_path <- file.path(actual_dir, entity, sprintf("split_%d.csv", split))
  actual <- read.csv(actual_path, check.names = FALSE)
  horizons <- intersect(c(1L, 7L, 14L), actual$h)

  data.frame(
    Entity = entity,
    modality = modality,
    partition = partition,
    split = split,
    horizon = horizons,
    absolute_error = abs(actual$new_cases[horizons] - forecast$fcst[horizons]),
    mase = abs(actual$new_cases[horizons] - forecast$fcst[horizons]) /
      rw_lookup[[entity]]
  )
}

message("Reading ", length(forecast_files), " forecast files...")
evaluation <- do.call(rbind, lapply(forecast_files, read_evaluation))

model_summary <- aggregate(
  mase ~ Entity + modality + partition + horizon,
  data = evaluation,
  FUN = function(x) c(mean = mean(x), sd = sd(x))
)
model_summary <- data.frame(
  model_summary[c("Entity", "modality", "partition", "horizon")],
  mean_mase = model_summary$mase[, "mean"],
  sd_mase = model_summary$mase[, "sd"]
)

hyperparameters <- do.call(rbind, lapply(names(feature_sets), function(modality) {
  path <- file.path(hyperparameter_dir, paste0(modality, "_hyperparameters.csv"))
  value <- read.csv(path, check.names = FALSE)
  value$modality <- modality
  value
}))

model_summary <- merge(
  model_summary,
  hyperparameters[c("Entity", "modality", "FeatPowSetIndex", "K", "P", "total_vars")],
  by.x = c("Entity", "modality", "partition"),
  by.y = c("Entity", "modality", "FeatPowSetIndex"),
  all.x = TRUE
)
model_summary$predictors <- mapply(
  subset_label, model_summary$modality, model_summary$partition
)

best_index <- unlist(lapply(
  split(seq_len(nrow(model_summary)),
        interaction(model_summary$Entity, model_summary$modality,
                    model_summary$horizon, drop = TRUE)),
  function(index) index[which.min(model_summary$mean_mase[index])]
))
best_models <- model_summary[best_index, ]
best_models <- best_models[order(
  best_models$horizon, best_models$Entity, best_models$mean_mase
), ]

modality_summary <- aggregate(
  mean_mase ~ modality + horizon,
  data = best_models,
  FUN = function(x) c(mean = mean(x), sd = sd(x))
)
modality_summary <- data.frame(
  modality_summary[c("modality", "horizon")],
  mean_mase = modality_summary$mean_mase[, "mean"],
  sd_across_countries = modality_summary$mean_mase[, "sd"]
)
modality_summary <- modality_summary[order(
  modality_summary$horizon, modality_summary$mean_mase
), ]

country_winners <- do.call(rbind, lapply(
  split(seq_len(nrow(best_models)),
        interaction(best_models$Entity, best_models$horizon, drop = TRUE)),
  function(index) best_models[index[which.min(best_models$mean_mase[index])], ]
))
country_winners <- country_winners[order(
  country_winners$horizon, country_winners$Entity
), ]

write.csv(model_summary, file.path(table_dir, "all_model_summaries.csv"),
          row.names = FALSE)
write.csv(best_models, file.path(table_dir, "best_subset_by_modality.csv"),
          row.names = FALSE)
write.csv(modality_summary, file.path(table_dir, "modality_summary.csv"),
          row.names = FALSE)
write.csv(country_winners, file.path(table_dir, "country_winners.csv"),
          row.names = FALSE)

png(file.path(figure_dir, "modality-performance.png"), width = 1400, height = 850,
    res = 150)
par(mfrow = c(1, 3), mar = c(8, 4, 4, 1))
for (horizon in c(1, 7, 14)) {
  values <- modality_summary[modality_summary$horizon == horizon, ]
  order_index <- order(values$mean_mase)
  values <- values[order_index, ]
  barplot(
    values$mean_mase,
    names.arg = values$modality,
    las = 2,
    col = "#4472C4",
    ylab = "Mean MASE",
    main = paste(horizon, "day horizon"),
    ylim = c(0, max(modality_summary$mean_mase) * 1.15)
  )
  abline(h = 1, lty = 2, col = "#C00000")
}
dev.off()

message("Wrote result summaries to ", table_dir, " and ", figure_dir)
