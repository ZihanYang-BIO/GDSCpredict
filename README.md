# GDSCpredict

![R](https://img.shields.io/badge/R-%3E%3D4.1.0-blue)
![License](https://img.shields.io/badge/License-MIT-yellow)
![Task](https://img.shields.io/badge/Task-Drug%20Response%20Prediction-green)

R package for predicting GDSC2 drug response (`LN_IC50`) from drug molecular features and cell gene-expression profiles.

## Overview

**GDSCpredict** provides reproducible R inference for a trained two-branch neural network that combines **987 drug molecular features** (Morgan fingerprints + RDKit descriptors) and **1,000 gene-expression features** (log2(TPM + 1)) to predict fitted **LN_IC50** values from the Genomics of Drug Sensitivity in Cancer (GDSC2) dataset.

<img width="998" height="568" alt="image" src="https://github.com/user-attachments/assets/577b341c-760f-499f-8e44-bff5bfcb78b4" />



*Data integration, grouped partitioning, model training, evaluation and interpretation workflow.*

## Key Features

- **Multimodal prediction**: combines drug molecular structure and cell gene expression.
- **Grouped evaluation**: related cell models were kept within one partition to prevent leakage.
- **Model interpretation**: permutation importance and SHAP analysis across both branches.
- **Reproducible inference**: identical numeric predictions from exported weights and preprocessing parameters.
- **Example data**: bundled `input_features.csv` for immediate testing.

## Installation

Install directly from GitHub:

```r
# install.packages("remotes")
remotes::install_github("ZihanYang-BIO/GDSCpredict")
```

## Quick Start

### 1. Load the package

```r
library(GDSCpredict)
```

### 2. Predict from the example feature file

```r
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

### 3. Input requirements

- Input must be a `data.frame` with numeric columns.
- The model expects **987 molecular features** and **1,000 gene-expression features**.
- Columns are matched by name; column order does not matter.
- Required values must be finite and numeric.
- Gene expression is on the `log2(TPM + 1)` scale.

## Model Performance

Evaluated on **20,781 held-out drug–cell pairs from 142 cells**:

| Model | MSE | RMSE | MAE | Pearson r | Predictive R² | Within-drug r |
|---|---:|---:|---:|---:|---:|---:|
| Drug mean baseline | 2.149 | 1.466 | 1.101 | 0.841 | 0.705 | — |
| Joint neural network (1,000 genes) | **1.762** | **1.327** | **0.995** | **0.871** | **0.758** | **0.448** |

The joint model reduced RMSE by 9.5% and increased predictive R² from 0.705 to 0.758 relative to the drug-mean baseline.


<img width="998" height="825" alt="image" src="https://github.com/user-attachments/assets/dc857545-5a30-4545-b38e-03697a46feda" />



*Predicted versus observed LN_IC50 for the joint model on held-out cells.*

## Model Interpretation

- **Whole-branch permutation importance**: shuffling molecular features increased test RMSE by approximately **1.968**; shuffling expression features increased it by **0.371**. Both branches contributed, with stronger reliance on drug molecular information.
- **SHAP analysis**: **PTK7**, **PDLIM1**, and **RNVU1-7** were among the most influential gene features. Higher PTK7/PDLIM1 expression generally contributed toward lower predicted LN_IC50, while higher MIR100HG contributed toward higher predicted LN_IC50.
- SHAP values describe model associations learned from the data, not causal effects.

<img width="998" height="720" alt="image" src="https://github.com/user-attachments/assets/b363591a-f4f5-4449-9362-41f96c2c2e1e" />



*Top gene features ranked by mean absolute SHAP value in the joint model.*

## Limitations

- All test drugs were represented in training; the model is not validated for completely unseen compounds.
- 70.4% of fitted IC50 values fell outside the experimentally tested concentration interval and carry experimental uncertainty.
- Broad and Sanger expression profiles were combined without batch correction.
- Cell lines are not patient tumours; clinical utility requires further validation.

## Repository

- GitHub: https://github.com/ZihanYang-BIO/GDSCpredict
- Shiny app: https://ruoshuih24.shinyapps.io/gdsc-explorer/
- Dataset: GDSC2 via Kaggle, matched with Cell Model Passports expression profiles.
  
## Authors

- Zihan Yang (R Package Developer)
- Zichen Li (Machine Learning Modeler)
- Ruoshui Huang (Shiny Website Developer)

## Citation

If you use this package, please cite our project repository:

https://github.com/ZihanYang-BIO/GDSCpredict
## License

MIT License.
