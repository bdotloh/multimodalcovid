# Multimodal COVID-19 VAR variable selection

This project evaluates whether adding multimodal COVID-19 indicators improves
case-count forecasts from vector autoregression (VAR) models.

The analysis searches predictor subsets within five modalities:

- situation: deaths and reproduction rate
- genomics: mutation summary measures
- policy: government response indices
- social media: tweet volume and emotion intensities
- mobility: residential, workplace, and retail/recreation movement

For each country and predictor subset, the VAR lag order is selected using BIC.
The fitted model is evaluated over 15 rolling-origin splits. Forecast accuracy
is reported using mean absolute scaled error (MASE), relative to a one-step
random-walk forecast fitted on the training data. Lower MASE is better; values
below 1 beat that benchmark.

## Main finding

Situation indicators are the strongest modality on average, but only the
1-day-ahead models beat the random-walk benchmark on average. Performance is
strongly country- and horizon-dependent. See [RESULTS.md](RESULTS.md) for the
concise interpretation and [methodology.md](docs/methodology.md) for
limitations.

The broader project description, result report, and human/LLM contribution
statement are provided in [PROJECT_REPORT.md](PROJECT_REPORT.md).

## Project layout

```text
src/                    analysis and results-generation scripts
data/processed/         local private modelling dataset and public CV dates
data/generated/         local fold-level forecasts and hyperparameters
results/tables/         concise derived result tables
results/figures/        presentation-ready figures
docs/                   methodology and original presentation
```

## Data access

The source code, methodology, aggregate results, and figures are public. The
row-level modelling dataset is private and is not distributed in this
repository. To run the full model search, place an authorized copy at
`data/processed/master_dataset.csv`. See [data/README.md](data/README.md) for
the expected fields.

## Rebuild the summaries

The fold-level forecasts are generated artifacts and are intentionally ignored
by Git. With those files present under `data/generated/`, run:

```sh
Rscript src/summarise_results.R
```

Run one modality's full model search with:

```sh
Rscript src/run_var_models.R situation
```

Valid modalities are `situation`, `genomics`, `policy`, `socialmedia`, and
`mobility`.
