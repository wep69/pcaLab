experiment_fixture <- function(repeated = FALSE, unbalanced = FALSE) {
  m <- expand.grid(trt = c("A", "B", "C"), block = 1:3)
  m$observation_id <- paste0("plot", seq_len(nrow(m)))
  X <- cbind(yield = c(3, 4, 8, 5, 7, 9, 6, 3, 12),
             height = c(3, 5, 4, 6, 2, 8, 7, 9, 1),
             leaf = c(2, 6, 3, 8, 5, 4, 9, 7, 1))
  if (repeated) {
    m$unit <- m$observation_id
    m <- m[rep(seq_len(nrow(m)), each = 2), ]
    m$time <- rep(1:2, 9)
    m$observation_id <- paste0(m$unit, "-", m$time)
    X <- X[rep(seq_len(nrow(X)), each = 2), , drop = FALSE] + rep(c(0, 1), 9)
  }
  if (unbalanced) { m <- m[-1, ]; X <- X[-1, , drop = FALSE] }
  d <- pca_data(X, observation_id = m$observation_id, metadata = m)
  g <- if (repeated) pca_design(d, "trt", "block", "repeated", unit = "unit", time = "time") else
    pca_design(d, "trt", "block", "RCBD")
  list(data = d, design = g)
}

test_that("individual PCA equals classical PCA and prcomp eigenspectrum", {
  a <- experiment_fixture(); f <- pca_experiment(a$data, a$design, ncomp = 2)
  ref <- pca_fit(a$data, scale = TRUE, ncomp = 2)
  pc <- stats::prcomp(a$data$data, center = TRUE, scale. = TRUE)
  expect_equal(f$eigenvalues, ref$eigenvalues)
  expect_equal(unname(f$eigenvalues), pc$sdev[1:2]^2, tolerance = 1e-10)
  expect_equal(unname(tcrossprod(f$loadings)), unname(tcrossprod(pc$rotation[, 1:2])), tolerance = 1e-10)
  expect_equal(f$scores, ref$scores)
  expect_identical(f$extra$experiment$estimand, "total_observed_row_variation")
})

test_that("permuted design metadata aligns by observation ID", {
  a <- experiment_fixture(); m <- a$design$metadata
  g <- pca_design(m[9:1, ], "trt", "block", "RCBD")
  f <- pca_experiment(a$data, g)
  s <- pca_experiment_scores(f)
  expect_identical(s$observation_id, m$observation_id)
  expect_identical(s$trt, m$trt)
  expect_identical(s$.pca_unit_id, m$observation_id)
  expect_identical(f$extra$design_row_index, 9:1)
  expect_equal(unname(as.matrix(s[, colnames(f$scores)])), unname(f$scores))
})

test_that("unbalanced and repeated designs preserve all rows and units", {
  a <- experiment_fixture(unbalanced = TRUE)
  f <- pca_experiment(a$data, a$design)
  expect_equal(nrow(f$scores), 8)
  expect_equal(f$extra$experiment$n_units, 8)
  expect_true("block_treatment_imbalance_or_absence" %in% f$extra$experiment$design_flags)
  b <- experiment_fixture(repeated = TRUE, unbalanced = TRUE)
  h <- pca_experiment(b$data, b$design)
  expect_equal(nrow(h$scores), 17)
  expect_equal(h$extra$experiment$n_units, 9)
  expect_true("repeated_occasions" %in% h$extra$experiment$design_flags)
  expect_equal(length(unique(pca_experiment_scores(h)$.pca_unit_id)), 9)
  expect_identical(h$extra$experiment$row_weighting, "equal_rows")
})

test_that("experimental labels do not enter the unsupervised decomposition", {
  a <- experiment_fixture(); m <- a$data$metadata
  m$trt <- rev(m$trt)
  d <- pca_data(a$data$data, metadata = m)
  f <- pca_experiment(a$data, a$design)
  g <- pca_experiment(d, pca_design(d, "trt", "block", "RCBD"))
  expect_equal(f$eigenvalues, g$eigenvalues)
  expect_equal(f$scores, g$scores)
})

test_that("raw-scale and transformed PCA predict in fitted coordinates", {
  a <- experiment_fixture()
  for (tr in c("none", "log1p", "sqrt")) {
    f <- pca_experiment(a$data, a$design, scale = FALSE, transform = tr, ncomp = 2)
    expect_equal(predict(f, a$data$data), f$scores, tolerance = 1e-10)
  }
})

test_that("unsupported analysis levels, incomplete or invalid data fail closed", {
  a <- experiment_fixture()
  expect_error(pca_experiment(a$data, a$design, level = "unknown"), "Unsupported level")
  expect_error(pca_experiment(a$data, a$design, method = "robust"), "Only method")
  expect_error(pca_experiment(a$data, a$design, center = FALSE), "center=TRUE")
  for (k in list(0, 1.5, 4, NA_real_, Inf)) expect_error(pca_experiment(a$data, a$design, ncomp = k), "ncomp")
  X <- a$data$data; X[1, 1] <- NA_real_
  expect_error(pca_experiment(pca_data(X, metadata = a$data$metadata), a$design), "complete data")
  X[, 1] <- 1
  expect_error(pca_experiment(pca_data(X, metadata = a$data$metadata), a$design), "nonconstant")
})

test_that("metadata conflicts, changed keys and stale score identities are rejected", {
  a <- experiment_fixture(); m <- a$data$metadata; m$PC1 <- seq_len(nrow(m))
  d <- pca_data(a$data$data, metadata = m)
  expect_error(pca_experiment(d, pca_design(d, "trt", "block", "RCBD")), "conflict")
  m <- a$data$metadata; m$trt[1] <- "B"
  d <- pca_data(a$data$data, metadata = m)
  expect_error(pca_experiment(d, a$design), "do not match")
  f <- pca_experiment(a$data, a$design); rownames(f$scores) <- rev(rownames(f$scores))
  expect_error(pca_experiment_scores(f), "row identity")
})

test_that("legacy iid inference is blocked for experimental fits", {
  a <- experiment_fixture(repeated = TRUE); f <- pca_experiment(a$data, a$design)
  for (fun in list(pca_test, pca_boot, pca_stability, pca_parallel, pca_cv, pca_cluster_stability))
    expect_error(fun(f), "design-aware")
  expect_error(pca_ncomp(f, methods = "parallel"), "descriptive")
  expect_setequal(pca_ncomp(f)$recommendations$method, c("scree", "cumulative"))
  expect_error(pca_group(f, a$data$metadata$trt, region = "bootstrap"), "design-aware")
  expect_equal(nrow(pca_group(f, a$data$metadata$trt, region = "none")$centroids), 3)
})

test_that("experimental fit survives RDS round trip and accepts phase 02C origin", {
  a <- experiment_fixture(); f <- pca_experiment(a$data, a$design)
  path <- tempfile(); saveRDS(f, path); h <- readRDS(path); unlink(path)
  expect_identical(pca_experiment_scores(f), pca_experiment_scores(h))
  expect_identical(pca_object_audit(h)$status, "current_schema")
  g <- pca_fit(a$data, ncomp = 2); g$version <- "0.2.0"
  expect_identical(pca_object_audit(g)$status, "current_schema")
})
