# Data access

The row-level modelling dataset used by this project is private and is not
included in the public repository.

Authorized users can run the full model search by placing the dataset at:

```text
data/processed/master_dataset.csv
```

The modelling scripts expect one row per country and day. Required columns
depend on the selected modality and include:

- identifiers: `Entity`, `Day`
- outcome: `new_cases`
- situation: `new_deaths`, `reproduction_rate`
- genomics: `mCnt_mean`, `smCnt_mean`, `mCnt_sd`, `smCnt_sd`
- policy: `GovernmentResponseIndex_Average`,
  `ContainmentHealthIndex_Average`, `EconomicSupportIndex`,
  `StringencyIndex_Average`
- social media: `tweet_count_scaled`, `tweet_anger_intensity`,
  `tweet_sadness_intensity`, `tweet_happy_intensity`,
  `tweet_fear_intensity`
- mobility: `residential`, `workplaces`, `retail_and_recreation`

Aggregate model results and figures are public under `results/`.
