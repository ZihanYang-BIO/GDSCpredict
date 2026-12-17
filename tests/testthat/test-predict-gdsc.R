test_that("bundled example predictions reproduce reference values", {
  input_path <- system.file("examples", "input_features.csv",
                            package = "GDSCpredict")
  expected_path <- system.file("examples", "expected_predictions.csv",
                               package = "GDSCpredict")
  x <- read.csv(input_path, check.names = FALSE)
  expected <- read.csv(expected_path)
  pred <- predict_gdsc(x)
  expect_equal(pred, expected$predicted_LN_IC50, tolerance = 1e-4)
})

test_that("input validation catches missing features and non-finite values", {
  input_path <- system.file("examples", "input_features.csv",
                            package = "GDSCpredict")
  x <- read.csv(input_path, check.names = FALSE)
  expect_error(predict_gdsc(x[, -1, drop = FALSE]), "Missing required")
  x[1, 1] <- NA_real_
  expect_error(predict_gdsc(x), "finite")
})
