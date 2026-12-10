# New R10 recipes only. Run chapter in order. R execution pending.
# r10-39-case-a, eval=FALSE
library(pcaLab)
path <- system.file("validation","editorial09BR10","data",
                    "teaching_lab_balanced.csv",package="pcaLab")
stopifnot(nzchar(path))
d <- read.csv(path,check.names=FALSE,colClasses=c(observation_id="character"))
vars <- c("Yield_t_ha","Height_cm","Nitrogen_pct","Phosphorus_pct")
settings <- list(variables=vars,id="observation_id",design="RCBD",
  treatment="treatment",block="block",level="individual",ncomp=3L,
  scale=TRUE,cluster="hclust",cluster_dims=3L,k=3L)
a <- pca_explorer_analyze(d,settings)
print(a$ledger)
r <- pca_report_data(a,title="Constructed RCBD: individual PCA",
                     profile="scientific",include_observations=FALSE)
stopifnot(inherits(r,"pca_scientific_report"),r$session_role=="analysis")
print(names(r$tables)); print(r$notes)

# r10-39-render, eval=FALSE
out <- tempfile("pcalab_report_R10_"); dir.create(out)
text_manifest <- pca_report_render(r,file.path(out,"analysis.md"),figures=FALSE)
print(text_manifest)
if (requireNamespace("rmarkdown",quietly=TRUE) && rmarkdown::pandoc_available()) {
  html_manifest <- pca_report_render(r,file.path(out,"analysis.html"),figures=FALSE)
  word_manifest <- pca_report_render(r,file.path(out,"analysis.docx"),figures=FALSE)
  print(html_manifest); print(word_manifest)
}

# r10-39-snapshot-check, eval=FALSE
# The report should not change the frozen fit or the committed settings.
old <- serialize(list(a$fit$eigenvalues,a$fit$scores,a$settings),NULL)
second <- pca_report_data(a,title="Teaching copy",profile="teaching")
pca_report_render(second,tempfile(fileext=".md"),figures=FALSE)
new <- serialize(list(a$fit$eigenvalues,a$fit$scores,a$settings),NULL)
stopifnot(identical(old,new))
# Retain the full selected tables, not just the displayed rows.
for (nm in names(r$tables)) {
  tab <- r$tables[[nm]]
  if (is.data.frame(tab)) write.csv(tab,file.path(out,paste0(nm,".csv")),row.names=FALSE)
}

# r10-39-geometry, eval=FALSE
library(pcaLab)
ref <- system.file("validation","benchmark09A","reference",package="pcaLab")
stopifnot(dir.exists(ref))
x <- read.csv(file.path(ref,"separated_uv_profiles.csv"),check.names=FALSE)
X <- as.matrix(x[,paste0("V",1:4)]); rownames(X)<-x$profile_id
f <- pca_fit(X,scale=TRUE,ncomp=2)
p <- prcomp(X,center=TRUE,scale.=TRUE)
U <- f$loadings[,1:2,drop=FALSE]; W <- p$rotation[,1:2,drop=FALSE]
stopifnot(max(abs(f$eigenvalues[1:2]-p$sdev[1:2]^2))<1e-7)
stopifnot(norm(tcrossprod(U)-tcrossprod(W),"F")<1e-6)
stopifnot(max(abs(f$scores-f$processed_data%*%U))<1e-7)

# r10-39-stored-cluster, eval=FALSE
cl <- read.csv(file.path(ref,"oracle_clustering.csv"))
stopifnot(isTRUE(all.equal(cl$coverage,cl$grouped/cl$n)))
print(cl[,c("scenario","method","k","coverage","ari_grouped","silhouette")])

# r10-39-pilot, eval=FALSE
sumtab <- read.csv(file.path(ref,"pilot_summary.csv"))
stopifnot(isTRUE(all.equal(sumtab$report_rate*sumtab$conditional_coverage,
                            sumtab$reported_and_covered)))
replicates <- read.csv(file.path(ref,"pilot_replicates.csv"))
replicates$width <- replicates$upper-replicates$lower
print(aggregate(width~scenario+metric,replicates,median,na.rm=TRUE))
print(sumtab[,c("scenario","metric","replicates","reported","covered",
               "conditional_coverage","reported_and_covered")])
