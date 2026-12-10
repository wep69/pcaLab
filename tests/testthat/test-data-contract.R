test_that("keyed metadata are reordered by identifiers, not position", {
  X <- matrix(1:12, 4, dimnames = list(letters[1:4], c("N", "P", "K")))
  meta <- data.frame(observation_id = c("d", "b", "a", "c"), block = c(4, 2, 1, 3))
  vm <- data.frame(variable_id = c("K", "N", "P"), unit = c("mg", "g", "kg"))
  d <- pca_data(X, metadata = meta, variable_metadata = vm)
  expect_s3_class(d, "pca_data")
  expect_identical(d$schema_version, 1L)
  expect_identical(d$metadata$observation_id, letters[1:4])
  expect_equal(d$metadata$block, 1:4)
  expect_identical(d$variable_metadata$unit, c("g", "kg", "mg"))
  expect_identical(pca_validate_data(d), d)
})

test_that("data contracts reject invalid identities and unsafe coercion", {
  X <- matrix(1:8, 4)
  expect_error(pca_data(X, observation_id = c("a", "a", "b", "c")), "unique")
  expect_error(pca_data(X, observation_id = c("a", " ", "b", "c")), "non-empty")
  expect_error(pca_data(X, observation_id = c("a", NA, "b", "c")), "non-missing")
  expect_error(pca_data(X, metadata = data.frame(observation_id = letters[1:4])), "exactly match")
  colnames(X) <- c("a", "a")
  expect_error(pca_data(X), "unique")
  expect_error(pca_data(matrix(as.character(1:8), 4)), "real numeric")
  expect_error(pca_data(matrix(as.complex(1:8), 4)), "real numeric")
  expect_error(pca_data(data.frame(a = 1:4, b = letters[1:4])), "numeric")
  expect_error(pca_data(1:8), "matrix or data frame")
})

test_that("missingness and constant policies are explicit", {
  X <- cbind(a = c(1, 2, NA, 4), b = rep(5, 4))
  d <- pca_data(X)
  expect_equal(d$audit$missing, c(1, 0))
  expect_identical(d$audit$constant, c(FALSE, TRUE))
  expect_error(pca_data(X, constant = "fail"), "Constant")
  expect_error(pca_data(X, missing = "fail"), "Missing")
  X[1, 1] <- Inf
  expect_error(pca_data(X), "Inf")
  X[1, 1] <- NaN
  expect_error(pca_data(X), "NaN")
  X[, 1] <- NA_real_
  expect_error(pca_data(X), "only missing")
})

test_that("stale contracts fail validation and RDS round trips are identical", {
  d <- pca_data(iris[1:10, 1:4])
  expect_identical(unserialize(serialize(d, NULL)), d)
  bad <- d; bad$metadata <- bad$metadata[10:1, , drop = FALSE]
  expect_error(pca_validate_data(bad), "Stale")
  expect_error(pca_fit(bad), "Stale")
  bad <- d; bad$audit$missing[1] <- 10L
  expect_error(pca_validate_data(bad), "Stale")
  bad <- d; bad$schema_version <- 2L
  expect_error(pca_validate_data(bad), "schema version")
})

test_that("ordinary fit preserves metadata and classical results", {
  X <- iris[1:30, 1:4]
  d <- pca_data(X)
  a <- pca_fit(X, scale = TRUE, ncomp = 2)
  b <- pca_fit(d, scale = TRUE, ncomp = 2)
  expect_equal(a$eigenvalues, b$eigenvalues, tolerance = 1e-10)
  expect_equal(a$scores, b$scores, tolerance = 1e-10)
  expect_identical(b$preprocessing$data_contract, d)
  expect_identical(b$preprocessing$retained_observation_ids, rownames(d$data))
  expect_error(pca_fit(d, method = "multiblock"), "specialized engine")
})

test_that("explicit omission tracks observation identity without changing contract", {
  X <- matrix(1:12, 4); X[2, 1] <- NA_real_
  d <- pca_data(X, observation_id = letters[1:4])
  p <- pca_preprocess(d, na_action = "omit")
  expect_identical(p$retained_observation_ids, c("a", "c", "d"))
  expect_identical(p$retained_metadata$observation_id, c("a", "c", "d"))
  expect_identical(p$data_contract, d)
  expect_equal(nrow(p$data), 3)
  expect_error(pca_preprocess(cbind(c(1, NA, NA), 1:3), na_action = "omit"), "two rows")
})

test_that("transformation domains are checked both on fit and projection", {
  X <- cbind(a = c(-1, 0, 2), b = 1:3)
  expect_error(pca_preprocess(X, transform = "log1p"), "> -1")
  X[1, 1] <- -.5
  expect_true(all(is.finite(pca_preprocess(X, transform = "log1p")$data)))
  f <- pca_fit(X, transform = "log1p")
  bad <- X; bad[1, 1] <- -1
  expect_error(predict(f, bad), "> -1")
  expect_error(pca_preprocess(X, transform = "sqrt"), "non-negative")
  expect_error(pca_preprocess(X, center = NA), "center")
  expect_error(pca_preprocess(matrix(as.character(1:8), 4)), "real numeric")
})

test_that("prediction checks names, supports reordering and single observations", {
  X <- iris[1:30, 1:4]
  f <- pca_fit(X, scale = TRUE, ncomp = 2)
  a <- predict(f, X[1:3, ])
  expect_equal(predict(f, X[1:3, 4:1]), a)
  expect_equal(predict(f, X[1, , drop = FALSE]), a[1, , drop = FALSE])
  bad <- X; names(bad)[1] <- "unknown"
  expect_error(predict(f, bad), "do not match")
  bad <- as.matrix(X); colnames(bad)[2] <- colnames(bad)[1]
  expect_error(predict(f, bad), "unique")
  expect_error(predict(f, unname(as.matrix(X))), "name the original")
  expect_error(predict(f, X[, -1]), "wrong number")
  Y <- unname(as.matrix(X)); g <- pca_fit(Y, ncomp = 2)
  expect_equal(dim(predict(g, Y[1, , drop = FALSE])), c(1L, 2L))
})

test_that("new compositional and dense functional fits align names before transforming", {
  X <- rbind(c(1, 2, 3), c(2, 5, 4), c(4, 3, 2), c(3, 1, 6), c(5, 2, 4))
  colnames(X) <- c("A", "B", "C")
  f <- pca_fit(X, method = "compositional", coordinate = "ilr", ncomp = 2)
  expect_equal(predict(f, X[1:2, 3:1]), predict(f, X[1:2, ]))
  expect_equal(dim(predict(f, X[1, , drop = FALSE])), c(1L, 2L))
  grid <- seq(0, 1, length.out = 5)
  Y <- outer(1:8, grid, function(a, t) sin(a + 2 * pi * t))
  colnames(Y) <- paste0("t", 1:5)
  g <- pca_fit(Y, method = "functional", grid = grid, ncomp = 2)
  expect_equal(predict(g, Y[1:2, 5:1]), predict(g, Y[1:2, ]))
})
