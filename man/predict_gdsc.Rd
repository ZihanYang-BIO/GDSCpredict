\name{predict_gdsc}
\alias{predict_gdsc}
\title{Predict GDSC2 drug response}
\usage{
predict_gdsc(newdata, model_path = NULL)
}
\arguments{
\item{newdata}{A non-empty data.frame with all 1,987 required numeric feature columns.}
\item{model_path}{Optional path to a compatible exported model JSON file.}
}
\value{
A numeric vector of predicted fitted LN_IC50 values, one per row.
}
\description{
Predicts fitted GDSC2 LN_IC50 values using the trained two-branch neural network.
}
\details{
The function performs inference only. It does not calculate Morgan fingerprints
or gene-expression features from raw drug structures or cell identifiers.
Inputs must use the same feature definitions and preprocessing as training.
}
\examples{
\dontrun{
x <- read.csv(system.file("examples", "input_features.csv",
                          package = "GDSCpredict"),
              check.names = FALSE)
predict_gdsc(x)
}
}
