test_that("complete and incomplete RCBD layouts count units", {
  m <- expand.grid(trt = letters[1:3], block = 1:4)
  m$observation_id <- paste0("p", 1:12)
  d <- pca_design(m, "trt", "block", "RCBD")
  expect_s3_class(d, "pca_design")
  expect_true(d$audit$classical_rcbd_layout)
  expect_true(d$audit$row_iid_blocked_by_structure)
  expect_equal(d$audit$n_units, 12)
  expect_equal(d$audit$block_cells$missing_cells, 0)
  bad <- pca_design(m[-1, ], "trt", "block", "RCBD")
  expect_equal(bad$audit$block_cells$missing_cells, 1)
  expect_false(bad$audit$classical_rcbd_layout)
  expect_false(bad$audit$treatment_cells$balanced_units)
})

test_that("factorial counts distinguish absent cells from unequal replication", {
  m <- expand.grid(A = c("a", "b"), B = c("c", "d"), rep = 1:3)
  m$observation_id <- paste0("p", 1:12)
  d <- pca_design(m, c("A", "B"), design = "factorial", crossed = list(c("A", "B")))
  expect_true(d$audit$treatment_cells$balanced_units)
  expect_equal(d$audit$treatment_cells$expected_cells, 4)
  expect_false(pca_design(m[-1, ], c("A", "B"))$audit$treatment_cells$balanced_units)
  bad <- pca_design(m[-c(1, 5, 9), ], c("A", "B"), crossed = list(c("A", "B")))
  expect_equal(bad$audit$crossed_cells[[1]]$missing_cells, 1)
  expect_true("incomplete_crossing" %in% bad$audit$flags)
})

test_that("repeated occasions and technical subsampling are distinguished", {
  m <- data.frame(observation_id = paste0("p", 1:8), plot = rep(1:4, each = 2),
                  trt = rep(c("A", "B"), each = 4), time = rep(c(0, 30), 4))
  d <- pca_design(m, "trt", design = "repeated", unit = "plot", time = "time")
  expect_equal(d$audit$n_units, 4)
  expect_true(d$audit$repeated_occasions)
  expect_false(d$audit$potential_pseudoreplication)
  expect_identical(d$audit$exchangeability, "not_assessed")
  m <- rbind(m, transform(m[1, ], observation_id = "technical"))
  d <- pca_design(m, "trt", design = "repeated", unit = "plot", time = "time")
  expect_true(d$audit$potential_pseudoreplication)
  expect_equal(d$audit$n_units, 4)
  expect_equal(sum(d$audit$treatment_cells$counts$n_units), 4)
  expect_error(pca_design(m, "trt", design = "repeated", time = "time"), "explicit unit")
  m$trt[2] <- "B"
  expect_error(pca_design(m, "trt", unit = "plot", time = "time"), "varies")
  expect_true(pca_design(m, "trt", unit = "plot", time = "time", within = "trt")$audit$repeated_occasions)
})

test_that("unequal visits and ordered time are recorded", {
  m <- data.frame(observation_id = letters[1:5], plot = c(1, 1, 2, 2, 2),
                  trt = c(1, 1, 2, 2, 2), day = ordered(c("a", "b", "a", "b", "c")))
  d <- pca_design(m, "trt", unit = "plot", time = "day", design = "repeated")
  expect_equal(unname(d$audit$occasions_per_unit), c(2L, 3L))
  expect_true("unequal_occasions_per_unit" %in% d$audit$flags)
  m$day <- as.character(m$day)
  expect_error(pca_design(m, "trt", unit = "plot", time = "day"), "ordered factor")
})

test_that("nested declarations reject reused child identities and cycles", {
  m <- data.frame(observation_id = letters[1:6], trt = rep(1:2, each = 3),
                  plot = 1:6, farm = rep(1:2, each = 3))
  expect_s3_class(pca_design(m, "trt", unit = "plot", nested = list(plot = "farm")), "pca_design")
  expect_error(pca_design(m, "trt", nested = list(plot = "farm", farm = "plot")), "Cyclic")
  expect_error(pca_design(m, "trt", nested = list(plot = "farm"), crossed = list(c("plot", "farm"))), "crossed")
  m$plot <- rep(1:3, 2)
  expect_error(pca_design(m, "trt", nested = list(plot = "farm")), "varies")
})

test_that("split plots preserve the assignment of whole plot factors", {
  m <- expand.grid(B = c("dry", "wet"), A = c("low", "high"), block = 1:3)
  m$observation_id <- paste0("p", seq_len(nrow(m)))
  m$wp <- paste(m$block, m$A, sep = "-")
  m$sp <- m$observation_id
  d <- pca_design(m, c("A", "B"), block = "block", design = "split_plot", unit = "sp",
                  whole_plot = "wp", whole_plot_factors = "A")
  expect_true("whole_plot_dependence" %in% d$audit$flags)
  expect_equal(d$audit$whole_plot$n_whole_plots, 6)
  expect_true(all(d$audit$whole_plot$subplot_counts$Freq == 2))
  expect_true(d$audit$row_iid_blocked_by_structure)
  m$A[2] <- "high"
  expect_error(pca_design(m, c("A", "B"), block = "block", design = "split_plot", unit = "sp",
                          whole_plot = "wp", whole_plot_factors = "A"), "Whole-plot")
})

test_that("contracts round trip and match data by key", {
  m <- data.frame(observation_id = letters[1:4], trt = rep(1:2, 2))
  d <- pca_design(m, "trt")
  expect_identical(pca_validate_design(d), d)
  expect_identical(pca_validate_design(unserialize(serialize(d, NULL))), d)
  expect_identical(pca_validate_design(d, m[4:1, ]), d)
  x <- pca_data(matrix(1:8, 4), observation_id = letters[1:4], metadata = m)
  expect_identical(pca_validate_design(d, x), d)
  m$trt[1] <- 2
  expect_error(pca_validate_design(d, m), "do not match")
  d$audit$n_units <- 999
  expect_error(pca_validate_design(d), "Stale")
})

test_that("bad declarations and keys fail without dropping rows", {
  m <- data.frame(observation_id = letters[1:4], trt = rep(1:2, 2), block = c(1, 1, 2, 2))
  expect_error(pca_design(m, "missing"), "existing")
  expect_error(pca_design(m, "trt", design = "RCBD"), "requires a block")
  expect_error(pca_design(m, "trt", fixed = "trt", random = "trt"), "disjoint")
  expect_error(pca_design(m, "trt", design = "factorial"), "at least two")
  expect_error(pca_design(m, "trt", design = "split_plot"), "requires whole_plot")
  m$trt[1] <- NA
  expect_error(pca_design(m, "trt"), "missing values")
  m$trt[1] <- 1; m$observation_id[2] <- m$observation_id[1]
  expect_error(pca_design(m, "trt"), "unique")
})

test_that("cell keys do not collide with separators in factor labels", {
  m <- data.frame(observation_id = letters[1:4], A = c("a:b", "a", "a:b", "a"),
                  B = c("c", "b:c", "b:c", "c"))
  d <- pca_design(m, c("A", "B"))
  expect_equal(d$audit$treatment_cells$observed_cells, 4)
  expect_true(d$audit$treatment_cells$balanced_units)
  expect_true(d$audit$row_iid_requires_review)
})
