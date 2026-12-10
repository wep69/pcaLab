# New R06 recipes only. Install pcaLab 0.8.0.9013 before running.
library(pcaLab)

# r06-data-registry, eval=FALSE
read_r06 <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets",
                      paste0(id, ".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Teaching dataset not found; install the updated pcaLab source.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE,
                  colClasses=c(observation_id="character"))
}

# r06-18-dimensions, eval=FALSE
g7 <- read_r06("G07")
traits7 <- c("N_g_kg", "P_g_kg", "K_g_kg", "Ca_g_kg", "Mg_g_kg")
X7 <- as.matrix(g7[traits7]); rownames(X7) <- g7$observation_id
f7 <- pca_fit(X7, center=TRUE, scale=TRUE, ncomp=2)
sel7 <- pca_ncomp(f7, methods=c("scree", "cumulative", "kaiser",
  "broken_stick", "parallel", "permutation"), cumulative_threshold=.90,
  nperm=399, seed=90613)
print(sel7$recommendations)
pa7 <- pca_parallel(f7, nperm=399, null="permutation", seed=90613)
print(data.frame(root=pa7$observed, upper=pa7$null_upper,
                 pass=pa7$observed > pa7$null_upper))

# r06-18-cv, eval=FALSE
cv7 <- pca_cv(f7, kmax=4, repeats=30, holdout=.1, seed=90613)
print(cv7$table)
print(colSums(is.finite(cv7$replicate_mse)))
# Complete independent training split and partial prediction of Mg.
set.seed(90613)
train <- sample(seq_len(nrow(X7)), 50)
ref <- prcomp(X7[train, , drop=FALSE], center=TRUE, scale.=TRUE)
ztest <- scale(X7[-train, , drop=FALSE], center=ref$center, scale=ref$scale)
errs <- sapply(1:4, function(k) {
  W <- ref$rotation[, seq_len(k), drop=FALSE]
  full <- ztest %*% W %*% t(W)
  Wo <- W[-5, , drop=FALSE]
  if (qr(Wo)$rank < k) return(c(full=mean((ztest-full)^2), Mg=NA))
  scores <- t(qr.solve(Wo, t(ztest[, -5, drop=FALSE])))
  pred <- drop(scores %*% t(W[5, , drop=FALSE]))
  c(full=mean((ztest-full)^2), Mg=mean((ztest[,5]-pred)^2))
})
print(errs)

# r06-18-highdim, eval=FALSE
g12 <- read_r06("G12")
X12 <- as.matrix(g12[setdiff(names(g12), "observation_id")])
rownames(X12) <- g12$observation_id
f12 <- pca_fit(X12, center=TRUE, scale=TRUE, ncomp=3)
stopifnot(qr(scale(X12))$rank <= nrow(X12)-1)
print(pca_ncomp(f12, methods=c("cumulative", "kaiser", "broken_stick", "rmt"))$recommendations)
