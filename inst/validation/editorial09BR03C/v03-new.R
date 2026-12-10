gb <- get_case('G02'); zb <- scale(gb$x)
stat_pc1 <- function(z) svd(z,nu=0,nv=0)$d[1]^2/(nrow(z)-1)
observed <- stat_pc1(zb)
set.seed(92103)
null_free <- replicate(399,stat_pc1(apply(zb,2,sample)))
null_block <- replicate(399, {
  q <- zb
  for (b in unique(gb$data$block)) {
    ix <- which(gb$data$block==b)
    for (j in seq_len(ncol(q))) q[ix,j] <- sample(zb[ix,j])
  }
  stat_pc1(q)
})
# Independent R draws: exact quantiles need not match NumPy draws.
rbind(free=c(q95=unname(quantile(null_free,.95)),
  p=(1+sum(null_free>=observed))/400),
  block=c(q95=unname(quantile(null_block,.95)),
  p=(1+sum(null_block>=observed))/400))
