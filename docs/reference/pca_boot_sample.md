# Draw one design-preserving bootstrap sample

Draw one design-preserving bootstrap sample.

## Usage

``` r
pca_boot_sample(plan, seed = NULL)
```

## Arguments

- plan:

  A plan from pca_boot_plan.

- seed:

  Optional nonnegative integer seed; restores caller RNG state when
  supplied.

## Value

Original-scale sampled data, reconstructed design, and source mapping.

## Details

Repeated units and lower-level entities receive new identifiers in each
independent sampled copy; all rows of a sampled entity are retained.

## Examples

``` r

f <- pca_fit(iris[,1:4],ncomp=2)
pca_boot_sample(pca_boot_plan(f,"iid",TRUE),seed=1)$map
d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
f <- pca_experiment(d,pca_design(d,"trt"),ncomp=2)
pca_boot_sample(pca_boot_plan(f,"stratified",TRUE),seed=2)$data$metadata
m <- expand.grid(day=1:3,plot=1:6); m$trt <- rep(rep(LETTERS[1:2],each=3),each=3)
m$observation_id <- paste0("p",1:18)
d <- pca_data(cbind(y=1:18,z=sin(1:18)),observation_id=m$observation_id,metadata=m)
f <- pca_experiment(d,pca_design(d,"trt",unit="plot",time="day",design="repeated"),ncomp=1)
pca_boot_sample(pca_boot_plan(f,"unit",TRUE),seed=3)$design$audit$n_units
```
