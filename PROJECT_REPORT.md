# Project Report: Multimodal COVID-19 VAR Variable Selection

## Project overview

This project investigates whether multimodal COVID-19 indicators improve
case-count forecasts produced by vector autoregression (VAR) models.

The analysis evaluates predictor subsets from five modalities:

- **Situation indicators:** deaths and reproduction rate
- **Genomics:** mutation summary measures
- **Policy:** government response indices
- **Social media:** tweet volume and emotion intensities
- **Mobility:** residential, workplace, and retail/recreation movement

For each country and predictor subset, the VAR lag order was selected using the
Bayesian information criterion (BIC). Models were evaluated using 15
rolling-origin cross-validation splits at 1-, 7-, and 14-day forecast horizons.
Forecast accuracy was measured using mean absolute scaled error (MASE), relative
to a random-walk forecast. Lower MASE is better, and a value below 1 indicates
that the model outperformed the random-walk benchmark.

## Results

Situation indicators were the strongest modality on average at every forecast
horizon.

| Forecast horizon | Best modality | Mean MASE | Interpretation |
| ---: | --- | ---: | --- |
| 1 day | Situation | 0.88 | Outperformed the random-walk benchmark on average |
| 7 days | Situation | 1.48 | Performed worse than the benchmark on average |
| 14 days | Situation | 2.53 | Performed substantially worse than the benchmark |

The results suggest that multimodal indicators are most useful for short-term
forecasting. At longer horizons, forecast accuracy deteriorated and varied
substantially between countries.

Important country-level findings include:

- At the 7-day horizon, the selected models beat MASE 1 only for Nigeria
  (genomics, MASE 0.66) and the United States (social media, MASE 0.59).
- At the 14-day horizon, Singapore's situation-indicator model was the only
  country winner below MASE 1, with MASE 0.89.
- India was particularly difficult to forecast at longer horizons. Its best
  selected model had MASE 3.21 at 7 days and MASE 6.04 at 14 days.

Overall, the evidence supports situation indicators as the most defensible
default predictor group. However, the best variable subset remains
country-specific, and the selected VAR models should not be treated as reliable
long-horizon forecasting models.

## Limitations

Predictor subsets were selected using the same cross-validation results used to
report their performance. The reported best-subset results may therefore be
optimistic. A stronger follow-up analysis would use nested cross-validation or
a separate holdout period.

The large variation in MASE across validation periods also shows that model
performance depends strongly on the epidemic period being forecast.

## Human and LLM contributions

The research idea, research questions, analysis design, brainstorming, initial
code, data collection, model execution, and original analysis were produced by
the human researcher.

The project directory organization, comparison of historical project versions,
reconstruction and summarization of completed model outputs, documentation, and
presentation of results were completed with the assistance of **OpenAI Codex,
an LLM-based coding agent powered by GPT-5**.

The LLM did not originate the research idea or independently conduct the
underlying research. Its role was to help organize, audit, summarize, document,
and present the existing human-led work.

## Code and data availability

The analysis code, methodology, aggregate results, and figures are publicly
available. The row-level modelling dataset remains private and is not included
in the public repository.

## Repository guide

- `src/run_var_models.R`: runs the VAR model search for a selected modality
- `src/summarise_results.R`: reconstructs summary tables and figures from the
  completed forecast outputs
- `results/tables/`: detailed model and country-level result tables
- `results/figures/`: presentation-ready result figures
- `docs/methodology.md`: methodology details and audit notes
- `archive/`: locally preserved historical versions, excluded from Git

