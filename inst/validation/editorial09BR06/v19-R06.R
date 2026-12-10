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

# r06-19-test, eval=FALSE
g7 <- read_r06("G07")
X <- as.matrix(g7[c("N_g_kg","P_g_kg","K_g_kg","Ca_g_kg","Mg_g_kg")])
rownames(X) <- g7$observation_id
f <- pca_fit(X, center=TRUE, scale=TRUE, ncomp=2)
tst <- pca_test(f, nperm=999, alpha=.05, variable_tests=TRUE,
                adjust="BH", seed=90613)
print(tst$global); print(tst$axes)
stopifnot(all(tst$global$p_value > 0))
stopifnot(all(tst$variable_index_q >= tst$variable_index_p-1e-12))

# r06-19-design-boundary, eval=FALSE
g2 <- read_r06("G02")
X2 <- as.matrix(g2[c("V1","V2","V3","V4")])
meta <- g2[c("observation_id","trt","block")]
d2 <- pca_data(X2, observation_id=meta$observation_id, metadata=meta)
design2 <- pca_design(d2, "trt", "block", design="RCBD")
f2 <- pca_experiment(d2, design2, level="individual", ncomp=2)
refusal <- try(pca_test(f2, nperm=19), silent=TRUE)
stopifnot(inherits(refusal, "try-error"))
print(pca_ncomp(f2, methods=c("scree","cumulative"))$recommendations)

# r06-19-associate, eval=FALSE
stopifnot(identical(rownames(tst$variable_index_q), rownames(f$loadings)))
k <- f$ncomp
# Only compare absolute loadings when both fits describe the same geometry.
stopifnot(max(abs(abs(f$loadings) - abs(tst$loadings[,seq_len(k),drop=FALSE]))) < 1e-6)
legacy <- pca_boot(f, nboot=199, seed=90613)
a0 <- pca_associate(f)
a1 <- pca_associate(f, test=tst, boot=legacy, alpha=.05,
                    min_sign_stability=.80)
print(a0); print(a1)
