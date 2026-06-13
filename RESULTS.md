# Results

## Executive summary

Adding situation indicators, especially deaths and reproduction rate, produced
the strongest VAR forecasts on average. The advantage is useful mainly for
short-range forecasting:

| Horizon | Best modality | Mean MASE | Interpretation |
| ---: | --- | ---: | --- |
| 1 day | Situation | 0.88 | Beats the random-walk benchmark on average |
| 7 days | Situation | 1.48 | Worse than the benchmark on average |
| 14 days | Situation | 2.53 | Substantially worse than the benchmark |

MASE is scaled against a random-walk forecast; lower is better and values below
1 beat the benchmark.

![Best subset performance by modality and horizon](results/figures/modality-performance.png)

## What the variable selection found

- Situation indicators rank first on average at all three horizons.
- At one day, all five modalities' best subsets average below MASE 1, though
  situation indicators are best.
- At seven and fourteen days, no modality beats the benchmark on average.
- Winning subsets vary by country. Situation indicators win most often, but
  genomics, policy, and social-media subsets are best for some countries.
- Results become much less stable at longer horizons; several selected models
  have standard deviations larger than their mean MASE.

## Country-level highlights

- At 7 days, selected models beat MASE 1 only for Nigeria (genomics, 0.66) and
  the United States (social media, 0.59).
- At 14 days, Singapore's situation model is the only country winner below
  MASE 1 (0.89).
- India is particularly difficult at longer horizons: its best selected model
  has MASE 3.21 at 7 days and 6.04 at 14 days.

## Interpretation

The evidence supports multimodal indicators as short-term signals, not as a
reliable replacement for stronger long-horizon forecasting methods. Situation
variables are the most defensible default feature group, but subset selection
should remain country-specific.

Because subsets were selected using the same cross-validation results used to
report performance, these estimates are optimistic. The next rigorous analysis
step is nested cross-validation or evaluation on a separate holdout period.

Detailed tables are in `results/tables/`.

