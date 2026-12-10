# Deterministic spectral fixture: known orthogonal basis, independently chosen roots.
alignment_fixture <- function(roots=c(4,2,1), k=2L, rotation=diag(3)) {
  U <- stats::contr.helmert(5)[,1:3,drop=FALSE]
  U <- sweep(U,2,sqrt(colSums(U^2)),"/")
  X <- sweep(U,2,sqrt(4*c(4,2,1)),"*")
  colnames(X) <- c("a","b","c")
  f <- pca_fit(X,scale=FALSE,ncomp=k)
  B <- rotation; S <- sweep(U,2,sqrt(4*roots),"*")
  Z <- S %*% t(B); sd <- apply(Z,2,stats::sd); names(sd) <- colnames(X)
  B <- B[,seq_len(k),drop=FALSE]; S <- S[,seq_len(k),drop=FALSE]
  dimnames(B) <- dimnames(f$loadings); colnames(S) <- colnames(B)
  C <- sweep(sweep(B,2,sqrt(roots[seq_len(k)]),"*"),1,sd,"/")
  list(f=f,d=list(loadings=B,scores=S,eigenvalues=roots[seq_len(k)],full_eigenvalues=roots,
    processed_sd=sd,correlation_loadings=C,variance_explained=roots[seq_len(k)]/sum(roots),total_inertia=sum(roots)))
}
test_that("assignment is globally optimal rather than greedy", {
  w <- rbind(c(9,8,0),c(8,0,0),c(0,0,9))
  expect_equal(pcaLab:::.pca_assignment_max(w),c(2L,1L,3L))
  expect_equal(pcaLab:::.pca_assignment_max(matrix(1,3,3)),1:3)
})
test_that("signs and permutation preserve score-loading reconstruction", {
  x <- alignment_fixture(rotation=diag(3)[,c(2,1,3)] %*% diag(c(-1,1,1)))
  a <- pca_align_draw(x$f,x$d)
  expect_equal(a$axis$draw_component,c(2L,1L))
  expect_equal(unname(a$loadings),unname(x$f$loadings),tolerance=1e-8)
  expect_equal(unname(a$scores %*% t(a$loadings)),unname(x$d$scores %*% t(x$d$loadings)),tolerance=1e-8)
  expect_equal(unname(a$eigenvalues),c(2,4))
  expect_equal(unname(a$correlation_loadings),unname(sweep(x$d$correlation_loadings[,a$axis$draw_component],2,a$axis$sign,"*")))
})
test_that("leading spectral subspaces are not matched-axis prefixes", {
  x <- alignment_fixture(rotation=diag(3)[,c(2,1,3)])
  a <- pca_align_draw(x$f,x$d)
  expect_equal(a$subspaces[[1]]$max_angle,90,tolerance=1e-6)
  expect_equal(a$subspaces[[2]]$max_angle,0,tolerance=1e-5)
})
test_that("ties at the retained boundary flag axes and subspaces", {
  x <- alignment_fixture(roots=c(4,2,2),k=2)
  a <- pca_align_draw(x$f,x$d)
  expect_true(a$axis$eligible[1]); expect_false(a$axis$eligible[2])
  expect_false(a$subspaces[[2]]$boundary_separated)
})
test_that("Procrustes preserves reconstruction and full score covariance", {
  theta <- pi/6; Q <- diag(3); Q[1:2,1:2] <- matrix(c(cos(theta),sin(theta),-sin(theta),cos(theta)),2)
  x <- alignment_fixture(rotation=Q)
  a <- pca_align_draw(x$f,x$d); s <- a$subspaces[[2]]
  expect_equal(unname(s$scores %*% t(s$loadings)),unname(x$d$scores %*% t(x$d$loadings)),tolerance=1e-8)
  expect_equal(unname(stats::cov(s$scores)),unname(s$score_covariance),tolerance=1e-8)
  expect_gt(abs(s$score_covariance[1,2]),.1)
  expect_null(s$eigenvalues)
})
test_that("invalid compact draws and diagnostic thresholds are rejected", {
  x <- alignment_fixture(); d <- x$d; d$scores[,1] <- d$scores[,1]*2
  expect_error(pca_align_draw(x$f,d),"spectral geometry")
  expect_error(pca_align_draw(x$f,x$d,gap_tol=-.1),"gap_tol")
  d <- x$d; rownames(d$loadings) <- rev(rownames(d$loadings))
  expect_error(pca_align_draw(x$f,d),"mismatched")
})
test_that("bootstrap alignment preserves attempt indices and raw draws", {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=6)
  a <- pca_boot_align(b)
  expect_identical(a$raw,b); expect_equal(nrow(a$ledger),5)
  expect_equal(a$n_aligned,b$n_valid)
  expect_true(all(a$axis_summary$n_eligible<=a$n_aligned))
  expect_equal(a$axis_summary$eligible_fraction_attempted,a$axis_summary$n_eligible/5)
})
test_that("failed refits and failed alignments are distinguished", {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),3,seed=6)
  b$draws[1] <- list(NULL); b$ledger$status[1] <- "failed"; b$n_valid <- sum(b$ledger$status=="valid")
  b$draws[[2]]$scores[,1] <- b$draws[[2]]$scores[,1]*2
  a <- pca_boot_align(b)
  expect_identical(a$ledger$alignment_status[1:2],c("refit_failed","failed"))
  expect_null(a$draws[[1]]); expect_null(a$draws[[2]])
})
test_that("legacy bootstrap correlations use the same raw sign as loadings", {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  set.seed(19); idx <- sample.int(nrow(f$processed_data),replace=TRUE)
  fb <- pcaLab:::.pca_boot_refit(f,f$processed_data[idx,,drop=FALSE],"same",idx)
  al <- pcaLab:::.pca_align_components(f$loadings,fb$loadings)
  s <- sweep(fb$scores[,al$permutation,drop=FALSE],2,al$signs,"*")
  b <- pca_boot(f,nboot=1,seed=19)
  expect_equal(unname(b$correlations[1,,]),unname(stats::cor(f$processed_data[idx,,drop=FALSE],s)),tolerance=1e-8)
})
