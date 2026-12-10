C_bad <- matrix(c(1,.9,.9,.9,1,-.9,.9,-.9,1),3,3)
e_bad <- eigen(C_bad,symmetric=TRUE)$values
stopifnot(min(e_bad)<0)
e_bad

Z12 <- scale(get_case('G12')$x)
S12 <- crossprod(Z12)/(nrow(Z12)-1)
p12 <- ncol(Z12)
tau12 <- sum(diag(S12))/p12
for (a in c(.05,.20,.50)) {
  Sh <- (1-a)*S12+a*tau12*diag(p12)
  ev <- eigen(Sh,symmetric=TRUE)$values
  stopifnot(min(ev)>0,abs(sum(ev)-sum(diag(S12)))<1e-8)
  print(c(alpha=a,minimum=min(ev),condition=max(ev)/min(ev)))
}
