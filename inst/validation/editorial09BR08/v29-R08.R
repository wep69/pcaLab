# New R08 recipes only. Install pcaLab 0.8.0.9015 before running.
library(pcaLab)

# r08-data-helpers, eval=FALSE
read_r08 <- function(id) {
  path <- system.file("validation", "editorial09BR01", "datasets", paste0(id,".csv"), package="pcaLab")
  if (!nzchar(path)) stop("Install the updated pcaLab source with registered datasets.")
  utils::read.csv(path, stringsAsFactors=FALSE, check.names=FALSE, colClasses=c(observation_id="character"))
}
response_r08 <- function(d) {
  x <- as.matrix(d[,grep("^V[0-9]+$",names(d)),drop=FALSE])
  rownames(x) <- d$observation_id
  x
}

# r08-29-a, eval=FALSE
d <- read_r08("G09"); f <- pca_fit(response_r08(d), scale=TRUE,ncomp=2)
if(requireNamespace("mclust",quietly=TRUE)) {
 a <- pca_cluster_probabilistic(f,k=3,modelNames="VVV",seed=19)
 stopifnot(max(abs(rowSums(a$membership_matrix)-1))<1e-8)
 print(a$soft_mass); print(a$membership); print(a$bic)
}
if(requireNamespace("e1071",quietly=TRUE)) {
 b <- pca_cluster_fuzzy(f,k=3,m=2,seed=42,nstart=12,iter.max=500)
 stopifnot(max(abs(rowSums(b$membership_matrix)-1))<1e-8)
 print(b$soft_mass); print(b$membership)
}

# r08-29-b, eval=FALSE
d <- read_r08("G11"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
if(requireNamespace("e1071",quietly=TRUE)) {
  for(m in c(1.5,2,2.5,3)) {
    b <- pca_cluster_fuzzy(f,k=3,m=m,seed=42,nstart=12,iter.max=500)
    print(c(m=m,entropy=b$mean_normalized_entropy,ambiguity=b$mean_ambiguity))
    print(b$soft_mass); print(pca_cluster_validate(b)$metrics)
  }
}
if(requireNamespace("mclust",quietly=TRUE)) {
 a <- pca_cluster_probabilistic(f,k=3,modelNames=c("EII","EEE","VVV"),seed=19)
 print(a$model_name); print(a$mean_normalized_entropy)
}

# r08-29-c, eval=FALSE
d <- read_r08("G10"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
if(requireNamespace("mclust",quietly=TRUE)) {
 a <- pca_cluster_probabilistic(f,k=3,modelNames=c("EII","EEE","VVV"),seed=19)
 print(a$soft_mass); print(head(a$membership[order(a$membership$ambiguity),],10))
}
if(requireNamespace("e1071",quietly=TRUE)) {
 b <- pca_cluster_fuzzy(f,k=3,m=2,seed=42,nstart=12,iter.max=500)
 print(b$soft_mass); print(pca_cluster_validate(b)$metrics)
}

# r08-29-density-example, eval=FALSE
z <- c(0,2,4,8,12)
logw <- cbind(log(.5)+dnorm(z,0,1,log=TRUE),log(.5)+dnorm(z,4,1,log=TRUE))
mx <- apply(logw,1,max); u <- exp(logw-mx); u <- u/rowSums(u)
logdensity <- mx+log(rowSums(exp(logw-mx)))
print(data.frame(z,u,logdensity,ambiguity=1-apply(u,1,max)))

# r08-29-covariance-grid, eval=FALSE
d <- read_r08("G09"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
if(requireNamespace("mclust",quietly=TRUE)) {
 cand <- list(spherical=list(method="mclust",k=3,modelNames="EII"),
              common=list(method="mclust",k=3,modelNames="EEE"),
              flexible=list(method="mclust",k=3,modelNames="VVV"),
              two=list(method="mclust",k=2,modelNames=c("EII","EEE","VVV")))
 a <- pca_cluster_grid(f,cand,seed=19)
 print(a$evaluation); print(a$warnings); print(a$errors)
}

# r08-29-label-audit, eval=FALSE
u <- rbind(A=c(.55,.35,.10),B=c(.20,.40,.40),C=c(.05,.15,.80),D=c(.4,.3,.3))
v <- u[,c(3,1,2)]
ent <- function(a)-rowSums(ifelse(a>0,a*log(pmax(a,.Machine$double.xmin)),0))
stopifnot(isTRUE(all.equal(ent(u),ent(v))))
print(cbind(hard1=max.col(u,ties.method="first"),hard2=max.col(v,ties.method="first"),max1=apply(u,1,max),max2=apply(v,1,max)))

# r08-29-fuzzy-audit, eval=FALSE
d <- read_r08("G09"); f <- pca_fit(response_r08(d),scale=TRUE,ncomp=2)
if(requireNamespace("e1071",quietly=TRUE)) {
 a <- pca_cluster_fuzzy(f,k=3,m=2,nstart=12,seed=42,iter.max=500)
 u <- a$membership_matrix; C <- a$engine$centers; z <- a$scores
 d2 <- vapply(seq_len(nrow(C)),function(j)rowSums(sweep(z,2,C[j,],"-")^2),numeric(nrow(z)))
 J <- sum(u^2*d2); PC <- sum(u^2)/nrow(u)
 XB <- J/(nrow(u)*min(as.numeric(dist(C))^2))
 print(c(J=J,PC=PC,MPC=(ncol(u)*PC-1)/(ncol(u)-1),XB=XB))
 print(pca_cluster_validate(a)$metrics)
}
