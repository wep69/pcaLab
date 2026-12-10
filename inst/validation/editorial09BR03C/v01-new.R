Z01 <- scale(get_case('G01')$x)
S01 <- crossprod(Z01)/(nrow(Z01)-1)
G01_dual <- tcrossprod(Z01)/(nrow(Z01)-1)
e1 <- eigen(S01, symmetric=TRUE)$values
e2 <- eigen(G01_dual, symmetric=TRUE)$values
stopifnot(max(abs(e1-e2[seq_along(e1)])) < 1e-8)

s01 <- svd(Z01)
T01 <- Z01 %*% s01$v[,1:2,drop=FALSE]
Zhat01 <- T01 %*% t(s01$v[,1:2,drop=FALSE])
row_loss <- rowSums((Z01-Zhat01)^2)
stopifnot(max(abs(rowSums(Z01^2)-rowSums(T01^2)-row_loss)) < 1e-8)
lev <- rowSums(s01$u[,1:2,drop=FALSE]^2)
stopifnot(abs(sum(lev)-2)<1e-8)
c(total=rowSums(Z01^2)[1], retained=rowSums(T01^2)[1],
  residual=row_loss[1], max_leverage=max(lev))
