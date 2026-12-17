#' Predict GDSC2 drug response
#'
#' Predicts fitted GDSC2 LN_IC50 values using the trained two-branch neural
#' network. Each row must contain the complete numeric feature vector used by
#' the model: 987 drug features followed by 1000 gene-expression features.
#' The required column names and order are stored in the bundled model; input
#' columns may be supplied in any order.
#'
#' @param newdata A non-empty data.frame with all 1,987 required numeric
#'   feature columns. Values must use the same feature definitions and
#'   preprocessing as the training pipeline.
#' @param model_path Optional path to a compatible exported model JSON file.
#'   By default, the model bundled with this package is used.
#'
#' @return A numeric vector of predicted fitted LN_IC50 values, one per row.
#'   Smaller values indicate greater drug sensitivity in the assay context.
#'
#' @details
#' The model was trained for known drugs and evaluated on held-out cell models.
#' Predictions are in natural-log IC50 units (IC50 in micromolar). This function
#' performs inference only; it does not calculate Morgan fingerprints or gene
#' expression features from raw drug structures or cell identifiers.
#'
#' @examples
#' \dontrun{
#' x <- read.csv(system.file("examples", "input_features.csv",
#'                           package = "GDSCpredict"),
#'               check.names = FALSE)
#' pred <- predict_gdsc(x)
#' head(pred)
#' }
#'
#' @export
predict_gdsc <- function(newdata, model_path = NULL) {
  if (!is.data.frame(newdata)) {
    stop("`newdata` must be a data.frame.", call. = FALSE)
  }
  if (nrow(newdata) < 1L) {
    stop("`newdata` must contain at least one row.", call. = FALSE)
  }
  if (anyDuplicated(names(newdata))) {
    stop("`newdata` contains duplicated column names.", call. = FALSE)
  }

  if (is.null(model_path)) {
    model_path <- system.file("extdata", "neural_export.json",
                              package = "GDSCpredict")
    if (!nzchar(model_path)) {
      stop("Bundled model file was not found. Reinstall GDSCpredict.",
           call. = FALSE)
    }
  }
  if (!file.exists(model_path)) {
    stop("Model file does not exist: ", model_path, call. = FALSE)
  }
  if (!requireNamespace("jsonlite", quietly = TRUE)) {
    stop("Package 'jsonlite' is required. Install it with install.packages('jsonlite').",
         call. = FALSE)
  }

  model <- jsonlite::fromJSON(model_path, simplifyVector = TRUE)
  required <- model$feature_names
  missing <- setdiff(required, names(newdata))
  if (length(missing)) {
    stop("Missing required feature columns: ",
         paste(utils::head(missing, 10L), collapse = ", "),
         if (length(missing) > 10L) " ..." else "",
         call. = FALSE)
  }

  xdf <- newdata[, required, drop = FALSE]
  numeric_cols <- vapply(xdf, is.numeric, logical(1))
  if (!all(numeric_cols)) {
    stop("All model feature columns must be numeric.", call. = FALSE)
  }
  x <- as.matrix(xdf)
  if (any(!is.finite(x))) {
    stop("Feature values must be finite; NA, NaN and Inf are not allowed.",
         call. = FALSE)
  }

  x <- sweep(sweep(x, 2L, model$input_mean, "-"),
             2L, model$input_scale, "/")

  apply_layer <- function(input, prefix, relu = TRUE) {
    w <- model$weights[[paste0(prefix, ".weight")]]
    b <- model$weights[[paste0(prefix, ".bias")]]
    out <- sweep(input %*% t(w), 2L, b, "+")
    if (relu) out[out < 0] <- 0
    out
  }

  d <- x[, seq_len(model$drug_dim), drop = FALSE]
  g <- x[, model$drug_dim + seq_len(model$gene_dim), drop = FALSE]
  d <- apply_layer(apply_layer(d, "drug.0"), "drug.3")
  g <- apply_layer(apply_layer(g, "gene.0"), "gene.3")
  y <- apply_layer(apply_layer(cbind(d, g), "head.0"),
                   "head.3", relu = FALSE)

  as.numeric(y) * model$target_scale + model$target_mean
}
