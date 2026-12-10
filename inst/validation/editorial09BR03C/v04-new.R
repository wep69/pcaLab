x10 <- get_case('G10')$x
vfull <- svd(scale(x10,scale=FALSE))$v[,1:2,drop=FALSE]
angle <- function(V,W) {
  cval <- svd(crossprod(V,W),nu=0,nv=0)$d
  max(acos(pmin(1,pmax(0,cval))))*180/pi
}
a10 <- vapply(seq_len(nrow(x10)),function(i) {
  vminus <- svd(scale(x10[-i,,drop=FALSE],scale=FALSE))$v[,1:2,drop=FALSE]
  angle(vfull,vminus)
},numeric(1))
c(maximum=max(a10),row=which.max(a10),median=median(a10),minimum=min(a10))
# Verify the centered scatter downdate separately.
zc <- scale(x10,scale=FALSE)
M <- crossprod(zc)
Mminus <- crossprod(scale(x10[-1,,drop=FALSE],scale=FALSE))
stopifnot(max(abs(Mminus-(M-nrow(x10)/(nrow(x10)-1)*tcrossprod(zc[1,]))))<1e-8)
