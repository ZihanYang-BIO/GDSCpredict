# GDSCpredict

R package for predicting GDSC2 drug response (`LN_IC50`) from drug molecular features and cell gene-expression profiles.

## Installation

```r
remotes::install_github("ZihanYang-BIO/GDSCpredict")
```

## Usage

```r
library(GDSCpredict)

f <- system.file("examples", "input_features.csv", package = "GDSCpredict")
df <- read.csv(f)

pred <- predict_gdsc(df)
pred
```

Expected output:

```r
[1] -2.4554466 -4.5020702 -0.1615536 4.5315181 2.3587688 1.6803067
```

The second value (`-4.5020702`) is the prediction for the docetaxel–TE-12 pair used in the report and Shiny example.

## Input requirements

- Input must be a `data.frame` with numeric columns.
- The model expects **987 molecular features** and **1,000 gene-expression features**.
- Columns are matched by name; column order does not matter.
- Required values must be finite and numeric.
- Gene expression is on the `log2(TPM + 1)` scale.

## Model performance

Evaluated on 20,781 held-out drug–cell pairs from 142 cells:

| Model | MSE | RMSE | MAE | Pearson r | Predictive R² | Within-drug r |
|---|---:|---:|---:|---:|---:|---:|
| Drug mean baseline | 2.149 | 1.466 | 1.101 | 0.841 | 0.705 | — |
| Joint neural network (1,000 genes) | **1.762** | **1.327** | **0.995** | **0.871** | **0.758** | **0.448** |

The joint model reduced RMSE by 9.5% and increased predictive R² from 0.705 to 0.758 relative to the drug-mean baseline.

## Model interpretation

- Whole-branch permutation importance: shuffling molecular features increased test RMSE by approximately **1.968**; shuffling expression features increased it by **0.371**.
- SHAP analysis identified **PTK7**, **PDLIM1**, and **RNVU1-7** among the most influential gene features.
- SHAP values describe model associations learned from the data, not causal effects.

## Limitations

- All test drugs were represented in training; the model is not validated for completely unseen compounds.
- 70.4% of fitted IC50 values fell outside the tested concentration interval and carry experimental uncertainty.
- Broad and Sanger expression profiles were combined without batch correction.
- Cell lines are not patient tumours; clinical utility requires further validation.

## Authors

- Zihan Yang (R Package Developer)
- ML modeler
- Shiny website developer

## Citation

If you use this package, please cite our project repository:
https://github.com/ZihanYang-BIO/GDSCpredict

## Repository

- GitHub: https://github.com/ZihanYang-BIO/GDSCpredict
- Shiny app: https://ruoshuih24.shinyapps.io/gdsc-explorer/

## License

MIT License.
