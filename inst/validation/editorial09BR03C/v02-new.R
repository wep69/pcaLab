z7 <- scale(get_case('G07')$x)
s7 <- svd(z7)
L7 <- sweep(s7$v,2,s7$d/sqrt(nrow(z7)-1),'*')
Rfull7 <- cor(z7)
Rplane7 <- tcrossprod(L7[,1:2,drop=FALSE])
res7 <- Rfull7-Rplane7
h7 <- diag(Rplane7)
bound7 <- sqrt(outer(pmax(0,1-h7),pmax(0,1-h7)))
stopifnot(max(abs(res7)-bound7)<1e-8)
c(full=Rfull7[1,2],plane=Rplane7[1,2],omitted=res7[1,2],
  max_pair=max(abs(res7[upper.tri(res7)])))

for (a in c(0,.5,1)) {
  Dk <- s7$d[1:2]
  A <- sweep(s7$u[,1:2,drop=FALSE],2,Dk^a,'*')
  B <- sweep(s7$v[,1:2,drop=FALSE],2,Dk^(1-a),'*')
  target <- sweep(s7$u[,1:2,drop=FALSE],2,Dk,'*') %*%
    t(s7$v[,1:2,drop=FALSE])
  stopifnot(max(abs(A%*%t(B)-target))<1e-8)
}
