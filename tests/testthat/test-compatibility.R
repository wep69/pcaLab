legacy_fit <- function(f) {
  f$schema_version <- NULL
  f$version <- "0.1.0"
  f
}

test_that("new fits and streaming fits record their creation schema", {
  for (method in c("classical", "incremental")) {
    f <- pca_fit(iris[, 1:4], method = method, ncomp = 2)
    expect_identical(f$version, as.character(utils::packageVersion("pcaLab")))
    expect_identical(f$schema_version, 1L)
    expect_identical(pca_object_audit(f)$status, "current_schema")
  }
})

test_that("legacy upgrade adds metadata only and is idempotent", {
  f <- legacy_fit(pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2))
  expect_identical(pca_object_audit(f)$status, "eligible")
  g <- pca_upgrade_fit(f)
  expect_identical(unclass(g)[names(f)], unclass(f))
  expect_identical(g$version, "0.1.0")
  expect_false(g$schema_migration$inference_revalidated)
  expect_identical(pca_upgrade_fit(g), g)
  expect_equal(predict(g, iris[1:3, 1:4]), predict(f, iris[1:3, 1:4]))
  expect_identical(pca_reconstruct(g), pca_reconstruct(f))
})

test_that("incremental migration retains empty scores and prediction", {
  f <- legacy_fit(pca_fit(iris[, 1:4], method = "incremental", ncomp = 2))
  g <- pca_upgrade_fit(f)
  expect_identical(unclass(g)[names(f)], unclass(f))
  expect_equal(nrow(g$scores), 0)
  expect_equal(predict(g, iris[1:3, 1:4]), predict(f, iris[1:3, 1:4]))
})

test_that("unknown versions and corrupted geometry fail closed", {
  f <- legacy_fit(pca_fit(iris[, 1:4], ncomp = 2))
  f$version <- "9.9.9"
  expect_error(pca_upgrade_fit(f), "invalid_or_unknown")
  f$version <- "0.1.0"; f$schema_version <- 2L
  expect_error(pca_upgrade_fit(f), "invalid_or_unknown")
  f$schema_version <- NULL; f$loadings <- f$loadings[-1, , drop = FALSE]
  expect_error(pca_upgrade_fit(f), "invalid_or_unknown")
})

test_that("specialized and callback fits require review", {
  f <- pca_fit(iris[, 1:4], method = "kernel", ncomp = 2)
  expect_identical(pca_object_audit(f)$status, "manual_review")
  expect_error(pca_upgrade_fit(f), "manual_review")
  g <- legacy_fit(pca_fit(iris[, 1:4], ncomp = 2))
  g$extra$predict_function <- identity
  expect_identical(pca_object_audit(g)$callbacks, "predict_function")
  expect_error(pca_upgrade_fit(g), "manual_review")
})

test_that("design attaches by observation key without changing estimates", {
  m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
  d <- pca_data(iris[, 1:4], metadata = m)
  f <- pca_fit(d, ncomp = 2)
  design <- pca_design(m[150:1, ], "trt")
  g <- pca_attach_design(f, design)
  expect_identical(g$scores, f$scores)
  expect_identical(g$loadings, f$loadings)
  expect_identical(g$extra$design_row_index, 150:1)
  expect_identical(pca_object_audit(g)$status, "current_schema")
  expect_identical(pca_attach_design(g, design), g)
  expect_identical(pca_attach_design(pca_fit(d$data, ncomp = 2), design, d)$extra$design_contract, design)
})

test_that("design attachment rejects mismatched data and stale contracts", {
  m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
  d <- pca_data(iris[, 1:4], metadata = m)
  f <- pca_fit(d, ncomp = 2)
  design <- pca_design(d, "trt")
  y <- d$data; y[1, 1] <- y[1, 1] + 1
  expect_error(pca_attach_design(pca_fit(y, ncomp = 2), design, d), "exactly match")
  bad <- design; bad$audit$n_units <- 0L
  expect_error(pca_attach_design(f, bad), "Stale")
  g <- pca_attach_design(f, design); g$extra$design_row_index[1] <- 2L
  expect_identical(pca_object_audit(g)$status, "invalid_or_unknown")
})

test_that("RDS round trip preserves current contracts and migration metadata", {
  m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
  d <- pca_data(iris[, 1:4], metadata = m)
  g <- pca_attach_design(pca_fit(d, ncomp = 2), pca_design(d, "trt"))
  path <- tempfile(fileext = ".rds")
  saveRDS(g, path, version = 3)
  h <- readRDS(path); unlink(path)
  expect_identical(g, h)
  expect_identical(pca_object_audit(h)$status, "current_schema")
  expect_equal(predict(g, iris[1:2, 1:4]), predict(h, iris[1:2, 1:4]))
})


test_that("candidate retains historical editorial creation versions", {
  f <- pca_fit(iris[, 1:4], ncomp = 2)
  expect_identical(f$version, "0.9.6")
  for (v in paste0("0.8.0.", 9019:9027)) {
    g <- f; g$version <- v
    expect_identical(pca_object_audit(g)$status, "current_schema")
    expect_identical(g$scores, f$scores)
    expect_identical(g$loadings, f$loadings)
  }
  f$version <- "9.9.9"
  expect_identical(pca_object_audit(f)$status, "invalid_or_unknown")
})
