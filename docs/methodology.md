# Methodology and audit notes

## Version decision

Three apparent versions were present. The top-level `v2` and `v3` directories
were identical except for RStudio metadata, so `v3` was not a distinct model
revision. The most complete source and compiled results were under the earlier
folder named `variable importance exp 3`. This clean project combines that
source with the completed fold-level outputs from the duplicated `v3` snapshot.

## Evaluation design

- Countries: Australia, India, Malaysia, Nigeria, Philippines, Singapore,
  South Africa, United Kingdom, and United States.
- Candidate models: one VAR for every non-empty subset of predictors within
  each modality, always including new cases.
- Lag selection: Schwarz/Bayesian information criterion (BIC), maximum lag 7.
- Validation: 15 expanding-window rolling-origin splits.
- Forecast horizons summarized here: 1, 7, and 14 days.
- Metric: absolute forecast error divided by the in-sample random-walk mean
  absolute error (MASE).

## Important limitations

The source is exploratory rather than a production pipeline. It contains
hard-coded modality selections and paths, and the original result-processing
script was run interactively. `src/summarise_results.R` therefore reconstructs
the final evaluation directly from the completed forecast CSVs.

The current comparison selects the best subset after reviewing the same
cross-validation results used to report its performance. That makes the
best-subset estimates optimistic. A stronger follow-up would use nested
cross-validation or a separate holdout period.

Large MASE standard deviations show substantial instability across epidemic
periods. Conclusions should focus on patterns across countries and horizons,
not isolated winning subsets.

