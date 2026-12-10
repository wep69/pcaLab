# Variable ranking, redundancy and consensus

**Code conventions.** The R code in this chapter is illustrative. Every
chunk is declared `eval = FALSE`, so no output shown here was produced
by the build, and some fragments use objects introduced in the narrative
or in an earlier chapter. Run the code in the order presented, in a
clean R session, after the initialization step.

Run this initialization once in a clean local R session before following
the examples.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`

> **Execution status.** This is an instructional source for pcaLab
> 0.8.0.9013. R examples are intentionally not evaluated during vignette
> rendering. Run each complete example locally after installing its
> dependencies. The HTML reading edition contains no computed R output;
> numerical illustrations are algebraic or identified independent
> references. All constructed agronomy data are synthetic, not evidence
> from a field trial. \## Visual summary

![Ranking, redundancy and consensus: scientific teaching infographic,
diagram and interpretation guide.](figures09D/pcaLab_22.svg)

Ranking, redundancy and consensus: scientific teaching infographic,
diagram and interpretation guide.

The numbered panels summarize this tutorial. Diagrams are schematic
unless numerical values are stated. The independent benchmark example in
vignette 39 is identified separately from R execution.

### Scientific question

A soil monitoring program may contain several nutrient ratios that
measure almost the same underlying contrast. Ranking each variable
independently can select a redundant panel. Distinguish the ranking
target, such as mean contribution or variance captured, from the
pairwise redundancy criterion. Compare rankings only after establishing
that the variable identifiers and metrics match.

### Learning objectives

After this tutorial, the reader should be able to explain the estimand,
reproduce the documented computation, identify an assumption that limits
interpretation, and record enough information to repeat the analysis.
This chapter concentrates on variable ranking, redundancy and consensus;
the integrated workflow is in `v00-start-here-integrated-workflow`.

### Worked reasoning and package workflow

The adapted passage below is drawn from the corresponding broad
tutorial. Some excerpts use objects created earlier in that tutorial;
use its preceding setup when following those blocks. The verification
and manual recipes later in this chapter are separate local exercises.

#### Variable ranking and redundancy (0.5.0)

Rank contributions, communalities and continuous cutoff persistence with
[`pca_variable_rank()`](https://wep69.github.io/pcaLab/reference/pca_variable_rank.md).
These criteria describe different properties, but weighted contribution
and communality are proportional for correlation PCA. The consensus
gives equal weight to contribution and persistence ranks, without
counting the proportional communality twice. This is a transparent
descriptive convention, not independent evidence or an automatic
selection rule. Complete linkage on one minus absolute Pearson
correlation screens redundant processed variables; all pairs within a
nonsingleton group satisfy the chosen cutoff up to roundoff. A
representative is suggested by the selected ranking. Biological meaning,
measurement quality and the intended use remain essential. No variable
is deleted.

\
`# Illustrative fragment: it relies on objects defined in the surrounding text.`\
[`pca_variable_rank`](https://wep69.github.io/pcaLab/reference/pca_variable_rank.md)`(``f_oc``, ``1``:``2``, ``"consensus"``)``$``ranking`\
[`pca_variable_redundancy`](https://wep69.github.io/pcaLab/reference/pca_variable_redundancy.md)`(``f_oc``, ``1``:``2``, threshold``=``.8``)``$``groups`

For experimental fits from the same source contracts, use
[`pca_variable_consensus()`](https://wep69.github.io/pcaLab/reference/pca_variable_consensus.md)
to compare ranks and selection across individual, raw mean, weighted
mean or adjusted mean levels. Fractions of fits selected are
descriptive, not bootstrap probabilities. Component matching is not
performed.

### A small verification: Correlation does not depend on unit conversion

The following separate exercise makes the core decision visible. It uses
either elementary R calculations or the package contract directly. Its
printed values must be generated in a local R session, not inferred from
a screenshot.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`X`` ``<-`` ``iris``[``,``1``:``4``]``; ``Y`` ``<-`` ``X``; ``Y``[``,``1``]`` ``<-`` ``1000``*``Y``[``,``1``]`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`cor`](https://rdrr.io/r/stats/cor.html)`(``X``)``-`[`cor`](https://rdrr.io/r/stats/cor.html)`(``Y``)``)``)``<``1e-12``)`

### Applied agronomy exercise

Create two almost duplicate traits and a third weakly correlated trait.
Compare rank and redundancy tables; change the redundancy threshold and
see which pairs become candidates for review. Compare separate mean and
individual fits, retaining the overlap of variable identities rather
than assuming rank equivalence.

Write down the unit of analysis, the transformation, the retained
dimension and the target quantity before running the exercise. Keep the
original and modified datasets separate. Record the input rows, variable
identities, diagnostics and any optional-engine availability in the
exercise notebook. In the interpretation, explain the difference between
the result that is expected mathematically and the result actually
observed after running the code.

### Interpretation and decision boundary

A high absolute correlation does not prove that one measurement can be
removed without agronomic consequences. Consider measurement cost,
temporal reliability and scientific role. Consensus rankings are
descriptive and do not resolve conflicting estimands automatically.

### Function contracts and independent recipes

These recipes reproduce the current Rd manual entries; each is intended
for a fresh R session and the examples are not run at build time.
Consult [`help()`](https://rdrr.io/r/utils/help.html) for the full
formal documentation. Optional dependencies are required only for their
respective features.

#### `pca_variable_rank()`

Rank variables without refitting PCA or deleting variables.

\
[`pca_variable_rank`](https://wep69.github.io/pcaLab/reference/pca_variable_rank.md)`(``fit``, components ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``fit``$``ncomp``)``,`\
`  criterion ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"contribution"``, ``"communality"``, ``"mean_contribution"``,`\
`    ``"persistence"``, ``"consensus"``)``, tolerance ``=`` ``1e-8``)`

- **fit:** Centered classical PCA fit.

- **components:** Strictly increasing positive retained component
  indices.

- **criterion:** Ranking criterion. Persistence and consensus require
  correlation PCA.

- **tolerance:** Geometry and boundary diagnostic tolerance.

**Returns:** List containing ranking table, criterion, components,
geometry and tie policy. Rank 1 is best.

Contribution uses eigenvalue-weighted subspace contribution; mean
contribution gives equal weight to axes. Communality is the
selected-axis sum of squared correlations. Persistence is the continuous
Ovalles-Collins interval fraction for selection on any chosen axis.
Consensus ranks the mean of the contribution and persistence ranks with
equal weights. For correlation PCA, weighted contribution and
communality are proportional; communality is reported separately rather
than counted twice. Ties use average ranks; display order is the
original variable order. Constant variables have undefined communality.
No inferential interpretation is warranted.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, scale``=``TRUE``, ncomp``=``3``)`\
[`pca_variable_rank`](https://wep69.github.io/pcaLab/reference/pca_variable_rank.md)`(``f``, ``1``:``2``)``$``ranking`\
[`pca_variable_rank`](https://wep69.github.io/pcaLab/reference/pca_variable_rank.md)`(``f``, `[`c`](https://rdrr.io/r/base/c.html)`(``1``,``3``)``, ``"persistence"``)``$``ranking`\
`f2`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, scale``=``FALSE``, ncomp``=``3``)`\
[`pca_variable_rank`](https://wep69.github.io/pcaLab/reference/pca_variable_rank.md)`(``f2``, ``1``:``2``, ``"communality"``)``$``ranking`

#### `pca_variable_redundancy()`

Cluster nonconstant processed variables by complete linkage using one
minus absolute Pearson correlation.

\
[`pca_variable_redundancy`](https://wep69.github.io/pcaLab/reference/pca_variable_redundancy.md)`(``fit``, components ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``fit``$``ncomp``)``,`\
`  threshold ``=`` ``0.90``, criterion ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"contribution"``, ``"communality"``,`\
`    ``"mean_contribution"``, ``"persistence"``, ``"consensus"``)``,`\
`  tolerance ``=`` ``1e-8``, max_variables ``=`` ``1000L``)`

- **fit:** Centered classical PCA fit.

- **components:** Positive retained axes for representative ranking.

- **threshold:** Minimum absolute Pearson correlation within each group,
  in (0,1\].

- **criterion:** Representative ranking criterion; see
  pca_variable_rank.

- **tolerance:** Geometry tolerance.

- **max_variables:** Maximum permitted number of variables before
  constructing the correlation matrix.

**Returns:** List with membership, group summaries, signed correlation
matrix, tree (NULL for one eligible variable), and settings.

The dendrogram is cut at one minus threshold. Every pair in a
nonsingleton group must meet the threshold up to roundoff; not all
highly correlated pairs need be in the same group. Negative and positive
correlations are treated equally. The highest ranked variable represents
its group; original variable order breaks exact ties. Constants are
explicitly excluded from clustering, not deleted from the fit. Singleton
minimum correlation is NA. Results describe the processed observations
or mean profiles, not causal or biological redundancy. The analyst must
consider domain knowledge before removing variables.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, scale``=``TRUE``, ncomp``=``3``)`\
[`pca_variable_redundancy`](https://wep69.github.io/pcaLab/reference/pca_variable_redundancy.md)`(``f``, ``1``:``2``)``$``groups`\
[`pca_variable_redundancy`](https://wep69.github.io/pcaLab/reference/pca_variable_redundancy.md)`(``f``, ``1``:``3``, threshold``=``.6``, criterion``=``"persistence"``)``$``membership`\
`x`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(``a``=``1``:``6``,b``=``6``:``1``,c``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``3``,``2``,``5``,``4``,``6``)``)`\
`f2`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``x``, scale``=``TRUE``, ncomp``=``2``)`\
[`pca_variable_redundancy`](https://wep69.github.io/pcaLab/reference/pca_variable_redundancy.md)`(``f2``, ``1``, threshold``=``.99``)``$``groups`

#### `pca_variable_consensus()`

Combine within-fit consensus ranks and summarize selection on any chosen
axis in each fit.

\
[`pca_variable_consensus`](https://wep69.github.io/pcaLab/reference/pca_variable_consensus.md)`(``fits``, components ``=`` ``NULL``, cutoff ``=`` ``0.50``,`\
`  tolerance ``=`` ``1e-8``)`

- **fits:** Uniquely named nonempty list of classical correlation PCA
  fits. Multiple fits must be experimental and share identical source
  data and design contracts and ordered variable identities.

- **components:** Common positive retained indices; NULL uses all
  indices through the minimum retained count. Select positive axes
  explicitly when needed.

- **cutoff:** Ovalles-Collins cutoff from 0.50 to 0.70.

- **tolerance:** Geometry and boundary tolerance.

**Returns:** List with ranking, per-fit detail, rank and logical
selection matrices, and settings.

Fits have equal weights. Within each fit, contribution and persistence
have equal weights. Communality is reported but not counted twice
because it is proportional to weighted contribution in correlation PCA.
The criteria are not independent evidence. No component matching is
done: comparisons concern variable summaries in the chosen subspaces.
Different transforms and experimental levels may yield different
scientific targets and are recorded in detail. Selection fractions count
fitted analyses, not independent replications or bootstrap
probabilities. No refitting, hypothesis test or automatic removal is
performed.

**Manual recipe (run as a separate block).**

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`pcaLab`](https://github.com/wep69/pcaLab)`)`\
`f`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``iris``[``,``1``:``4``]``, scale``=``TRUE``, ncomp``=``3``)`\
[`pca_variable_consensus`](https://wep69.github.io/pcaLab/reference/pca_variable_consensus.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``raw``=``f``)``, ``1``:``2``)``$``ranking`\
`d`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``iris``[``,``1``:``4``]``, metadata``=`[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`  observation_id``=`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``iris``)``, trt``=``iris``$``Species``)``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d``, ``"trt"``)`\
`i`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, ncomp``=``2``)`\
`m`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d``, ``g``, level``=``"means"``, ncomp``=``2``)`\
[`pca_variable_consensus`](https://wep69.github.io/pcaLab/reference/pca_variable_consensus.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual``=``i``, means``=``m``)``, ``1``:``2``)``$``ranking`\
[`pca_variable_consensus`](https://wep69.github.io/pcaLab/reference/pca_variable_consensus.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual``=``i``, means``=``m``)``, ``1``, cutoff``=``.70``)``$``detail`

## Expanded scientific tutorial (R06)

> **Reproducibility.** All new figures and numerical tables are
> independent Python calculations on synthetic teaching datasets or
> explicitly constructed mathematical examples. R code is supplied for
> local execution and is not evaluated in this reading edition.

\
`read_r06`` ``<-`` ``function``(``id``)`` ``{`\
`  ``path`` ``<-`` `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"validation"``, ``"editorial09BR01"``, ``"datasets"``,`\
`                      `[`paste0`](https://rdrr.io/r/base/paste.html)`(``id``, ``".csv"``)``, package``=``"pcaLab"``)`\
`  ``if`` ``(``!`[`nzchar`](https://rdrr.io/r/base/nchar.html)`(``path``)``)`` `[`stop`](https://rdrr.io/r/base/stop.html)`(``"Teaching dataset not found; install the updated pcaLab source."``)`\
`  ``utils``::`[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(``path``, stringsAsFactors``=``FALSE``, check.names``=``FALSE``,`\
`                  colClasses``=`[`c`](https://rdrr.io/r/base/c.html)`(``observation_id``=``"character"``)``)`\
`}`

### From a descriptive ranking to a scientifically justified measurement panel

A research team may measure several soil properties to characterize
spatial variability, compare fertilizer treatments or identify a smaller
panel for routine monitoring. A principal component analysis can
summarize a large correlation matrix, but a ranking of its variables is
not automatically a solution to a measurement-selection problem. The
ranking concerns a declared fitted space and a chosen mathematical
metric. The measurement panel may need to preserve distinct
physiological processes, support prediction on new plots, satisfy
analytical quality requirements or remain affordable. These objectives
are not encoded in a contribution percentage alone. This chapter
develops the descriptive ranking, redundancy grouping and cross-level
consensus functions implemented in pcaLab and shows how to use them
without confusing them with automated optimal variable selection.

We consider three distinct operations. First, rank individual variables
on a specified set of positive retained axes according to weighted
contribution, communality, mean-axis contribution or cutoff persistence.
Second, group variables with high absolute sample correlations and
designate a representative using one of those ranks. Third, compare
variable summaries across fitted experimental levels that share the same
source data and design contract. No operation automatically refits a
reduced PCA or removes a variable from the dataset. No result is a
p-value or a probability that a variable is scientifically relevant. An
analyst can use the results to design a subsequent study, but a selected
panel still requires validation appropriate to its purpose.

The exact package functions are
[`pca_variable_rank()`](https://wep69.github.io/pcaLab/reference/pca_variable_rank.md),
[`pca_variable_redundancy()`](https://wep69.github.io/pcaLab/reference/pca_variable_redundancy.md)
and
[`pca_variable_consensus()`](https://wep69.github.io/pcaLab/reference/pca_variable_consensus.md).
Their geometry is based on the exact variable metrics introduced in
chapter 20. The rank and redundancy modules require centered, unweighted
classical PCA on positive retained directions. The persistence and
consensus criteria additionally require correlation geometry. The
multiple-fit consensus requires named fits derived from the same
original experimental data and design contracts, with ordered active
variable identifiers in common. This is a meaningful restriction:
comparing arbitrary rankings that contain different active variable
sets, different rows or different target populations cannot be made
scientifically coherent by aligning displayed row positions.

The examples use G08 for synthetic soil measurements, G07 for a
contrasting nutrient-panel exercise, G02 for a balanced blocked
experiment and a deliberately constructed three-variable correlation
matrix to demonstrate a grouping property. None of the datasets is a
field study. The examples are not evidence that a real soil testing
program can safely omit a measurement. The independent reference results
were calculated separately from the R implementation and must not be
represented as execution of the package.

### Derivation of the ranking criteria

Let $`H`$ denote the chosen set of positive component indices of a
centered unweighted classical PCA. Denote its processed trait standard
deviations by $`s_j`$, its eigenvalues by $`\lambda_h`$, and the unit
eigenvector coefficients by $`v_{jh}`$. The contribution percentage of a
variable on a single axis is $`100v_{jh}^2`$. The total variance
captured for that variable by the selected axes is

``` math
a_j(H)=\sum_{h\in H}\lambda_hv_{jh}^2.
```

The weighted subspace contribution is
$`100a_j(H)/\sum_{h\in H}\lambda_h`$. Ranking by that share is
equivalent to ranking by $`a_j(H)`$, because the denominator is a common
positive value across all variables. The equal-axis contribution is
$`100|H|^{-1}\sum_{h\in H}v_{jh}^2`$. It gives every axis the same
weight regardless of its inertia. A researcher who needs to characterize
a small-variance contrast may find the equal-axis summary helpful. A
researcher who needs to prioritize preservation of captured total
inertia may prefer the weighted measure. The choice is part of the
definition of the ranking and should be recorded.

The communality is $`h_j^2=a_j(H)/s_j^2`$. In covariance geometry, a
variable with a large variance can contribute a large share of captured
total variance despite low communality. In correlation geometry all
nonconstant active variables have $`s_j=1`$, so $`a_j(H)=h_j^2`$.
Consequently the weighted contribution and communality produce the same
ordering, except for possible last-bit numerical differences or exact
ties. Treating the two proportional metrics as separate independent
votes would double-count the same information. They are still worth
displaying side by side because they express different denominators, but
they should not be interpreted as two independent confirmations of
importance.

The mean-axis contribution can differ from both weighted contribution
and communality even in correlation PCA. Consider an illustrative
two-axis solution with roots 2 and 0.5. Suppose the squared coefficients
of trait A on the two axes are 0.30 and 0.05, while those of trait B are
0.10 and 0.40. Trait A captures $`2(0.30)+0.5(0.05)=0.625`$ units of
standardized variance, whereas B captures $`2(0.10)+0.5(0.40)=0.40`$.
The weighted ranking puts A first. The mean-axis shares are 17.5 percent
and 25 percent respectively, placing B first. These numbers illustrate
the algebra of the metrics; they do not assert a fitted spectrum for a
particular dataset. The ordering changes because the first summary
emphasizes the larger eigenvalue and the second does not. Neither
ranking is inherently erroneous.

#### Persistence and consensus within one fit

The continuous Ovalles–Collins persistence fraction for selection on any
axis of $`H`$ is

``` math
F_j=\min\{1,\max[0,(\max_{h\in H}\sqrt{\lambda_h}|v_{jh}|-0.50)/0.20]\}.
```

It measures the fraction of the supported cutoff interval over which the
variable passes at least one chosen axis in the fixed correlation fit.
It is not a measure of probability across repeated samples. Because it
is clipped at both ends, distinct correlation magnitudes can have
identical persistence values. For example, two traits with maximum
absolute score correlations of 0.75 and 0.95 both have interval fraction
one. The saturation is intentional: both are selected throughout the
supported interval, apart from possible endpoint equality. It would be
misleading to break the tie by claiming the persistence metric
distinguishes them.

For each ranking criterion, the package ranks larger finite values ahead
of smaller ones and uses average ranks for ties. In a list of five
variables with scores $`(0.8,0.8,0.4,0.2,0.2)`$, the average ranks are
$`(1.5,1.5,3,4.5,4.5)`$. A tied rank conveys a partial ordering and
should not be replaced by a falsely precise sequence. The displayed
order uses original variable order as a deterministic secondary
ordering. This display convention is not additional scientific evidence.
If exact ties matter for choosing a representative, include an external
criterion such as assay precision or cost rather than interpret display
order as importance.

The package’s within-fit consensus combines the rank of weighted
contribution and the rank of persistence with equal weights. If
$`R_j^{(a)}`$ and $`R_j^{(F)}`$ are those ranks, the consensus score is

``` math
B_j=\tfrac12(R_j^{(a)}+R_j^{(F)}).
```

The final consensus rank orders these scores from smallest to largest,
with average ties. This is a transparent rank aggregation rule, not an
estimated optimal weighting for all studies. The communality rank is
reported but not added as a third independent vote in correlation
geometry. The equal-axis contribution is available as an alternative
ranking but is not an additional term in the implemented consensus. A
scientific reader should know which metrics are combined and why; a list
of many available criteria is not evidence that every criterion enters
the consensus.

The rank aggregation can lose information about the magnitude of
differences. A very small difference between two contributions may shift
their ranks by one; a large difference may also shift their ranks by
one. Conversely, equal clipped persistence values may mask differences
in the underlying critical cutoffs. Report the numeric metrics alongside
their ranks whenever decisions are consequential. Rank correlations can
summarize agreement between criteria, but high agreement is not evidence
of predictive validity. If the metrics are monotone transformations of
one another, perfect rank agreement follows from algebra and provides no
extra independent validation.

### Case A. Ranking soil properties in G08

The G08 synthetic soil dataset contains clay content, organic carbon,
pH, cation exchange capacity and bulk density. Their physical units
differ, so this example uses a correlation PCA to represent variation
standardized by each trait’s observed dispersion. The task is
descriptive prioritization on the first two positive axes, not
predicting a soil classification or a response to amendments. Soil pH is
a logarithmic measurement already defined by its measurement convention;
its inclusion as a standardized column is a declared choice of metric,
not an assertion that another logarithmic transformation should be
applied. Verify the active variable definitions before fitting.

| trait | weighted rank | mean-axis rank | persistence rank | consensus rank |
|----|----|----|----|----|
| clay_pct | 3.00000 | 4.00000 | 3.00000 | 3.00000 |
| organic_C_g_kg | 5.00000 | 5.00000 | 3.00000 | 5.00000 |
| pH | 1.00000 | 1.00000 | 3.00000 | 1.00000 |
| CEC_cmolc_kg | 2.00000 | 2.00000 | 3.00000 | 2.00000 |
| bulk_density_g_cm3 | 4.00000 | 3.00000 | 3.00000 | 4.00000 |

![G08: different rank targets. The consensus uses weighted contribution
and persistence, not mean-axis rank. Independent Python reference, not
an executed pcaLab result.](figuresR06/v22_01.svg)

G08: different rank targets. The consensus uses weighted contribution
and persistence, not mean-axis rank. Independent Python reference, not
an executed pcaLab result.

The independent G08 calculation gives the best weighted contribution
rank to pH, followed by cation exchange capacity, clay, bulk density and
organic carbon. The equal-axis ranking exchanges the positions of clay
and bulk density. Their rank association is 0.90, but the two orderings
are not identical. All five variables have an interval persistence
fraction of one for the any-axis rule on the selected plane; their
average persistence rank is therefore three. The consensus ordering in
this particular case is the same as the weighted contribution ordering
because the persistence term is constant across variables. That equality
is a consequence of the metric values, not evidence that the consensus
has combined two discriminating sources of information. In the report,
identify this saturation explicitly instead of presenting the consensus
as stronger evidence than the weighted rank alone.

\
`g8`` ``<-`` ``read_r06``(``"G08"``)`\
`traits8`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"clay_pct"``,``"organic_C_g_kg"``,``"pH"``,``"CEC_cmolc_kg"``,``"bulk_density_g_cm3"``)`\
`X8`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``g8``[``traits8``]``)``; `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``X8``)`` ``<-`` ``g8``$``observation_id`\
`f8`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X8``,center``=``TRUE``,scale``=``TRUE``,ncomp``=``3``)`\
`rw`` ``<-`` `[`pca_variable_rank`](https://wep69.github.io/pcaLab/reference/pca_variable_rank.md)`(``f8``,``1``:``2``,``"contribution"``)`\
`rmn`` ``<-`` `[`pca_variable_rank`](https://wep69.github.io/pcaLab/reference/pca_variable_rank.md)`(``f8``,``1``:``2``,``"mean_contribution"``)`\
`rp`` ``<-`` `[`pca_variable_rank`](https://wep69.github.io/pcaLab/reference/pca_variable_rank.md)`(``f8``,``1``:``2``,``"persistence"``)`\
`rc`` ``<-`` `[`pca_variable_rank`](https://wep69.github.io/pcaLab/reference/pca_variable_rank.md)`(``f8``,``1``:``2``,``"consensus"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``rw``$``ranking``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``rmn``$``ranking``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``rp``$``ranking``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``rc``$``ranking``)`\
`a`` ``<-`` ``rw``$``ranking`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``a``$``rank_contribution``-``a``$``rank_communality``)``<``1e-7``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``a``$``consensus_score``-``(``a``$``rank_contribution``+``a``$``rank_persistence``)``/``2``)``<``1e-10``)``)`

The identities are deterministic checks of the current metric
definitions. The code returns the ranks together with the underlying
numeric quantities and geometry metadata. The analyst should not assume
that the row order of `rw$ranking` is the same as the row order of
`rmn$ranking`: the display order changes with the chosen criterion. Use
the `variable` identifier to join two tables and preserve both rank
columns. A positional subtraction of ranks across differently sorted
tables can compare different variables and give meaningless agreement
measures.

#### Sensitivity of a rank to omission of one observation

An exploratory stability question is whether a descriptive ordering
changes after a small perturbation to the source matrix. In the
independent demonstration, each of the 80 G08 rows was omitted once, the
remaining matrix was restandardized, a classical PCA was refitted, and
the consensus ranks were recalculated on the leading two axes. These are
deterministic leave-one-row-out sensitivity refits, not bootstrap
samples and not cross-validation of predictive performance. The exercise
does not remove any observation permanently and does not identify an
outlier to discard. It asks how the ordering depends on the sample’s
individual observations.

![G08: leave-one-row rank sensitivity. 80 deterministic omission refits;
not bootstrap intervals and no observations permanently deleted.
Independent Python reference, not an executed pcaLab
result.](figuresR06/v22_05.svg)

G08: leave-one-row rank sensitivity. 80 deterministic omission refits;
not bootstrap intervals and no observations permanently deleted.
Independent Python reference, not an executed pcaLab result.

The display shows the empirical range and distribution of ranks across
the 80 omissions. Because the refits reuse most of the same data, the 80
ranks for a variable are highly dependent. Their quantiles are
descriptive sensitivity summaries, not confidence intervals with
guaranteed population coverage. A rank that changes often under
single-row omission may require cautious interpretation, especially if
the variables near the selection boundary have similar numeric
contributions. Conversely, an unchanged rank does not prove that the
same order will hold across new fields or seasons. The sampling
distribution must be evaluated using a scientifically justified sampling
plan if population uncertainty is the target.

The following local R recipe illustrates the same type of sensitivity,
without dropping any rows from the original data object. Its result is a
matrix indexed by omitted observation and variable identity. In an
experiment with repeated rows per unit, an analogous sensitivity
procedure would omit whole relevant units and refit the appropriate
aggregation or model, not independently remove arbitrary rows. This
example is limited to the synthetic observational G08 matrix.

\
`loo`` ``<-`` `[`t`](https://rdrr.io/r/base/t.html)`(`[`vapply`](https://rdrr.io/r/base/lapply.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``X8``)``)``, ``function``(``i``)`` ``{`\
`  ``fi`` ``<-`` `[`pca_fit`](https://wep69.github.io/pcaLab/reference/pca_fit.md)`(``X8``[``-``i``,,drop``=``FALSE``]``, center``=``TRUE``, scale``=``TRUE``, ncomp``=``2``)`\
`  ``ri`` ``<-`` `[`pca_variable_rank`](https://wep69.github.io/pcaLab/reference/pca_variable_rank.md)`(``fi``,``1``:``2``,``"consensus"``)``$``ranking`\
`  ``ri``$``rank``[`[`match`](https://rdrr.io/r/base/match.html)`(`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``X8``)``,``ri``$``variable``)``]`\
`}``, `[`numeric`](https://rdrr.io/r/base/numeric.html)`(`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``X8``)``)``)``)`\
[`colnames`](https://rdrr.io/r/base/colnames.html)`(``loo``)`` ``<-`` `[`colnames`](https://rdrr.io/r/base/colnames.html)`(``X8``)``; `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``loo``)`` ``<-`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``X8``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`apply`](https://rdrr.io/r/base/apply.html)`(``loo``,``2``,``range``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``X8``)``==``80``)`

A measurement program may decide to keep the two highest-ranked
variables, but this decision introduces a new threshold on an ordinal
quantity. The analyst should consider ties at the chosen boundary, the
underlying score difference, scientific coverage, and sensitivity to
preprocessing. If the two top-ranked variables describe almost the same
process, choosing both may omit a distinct lower-ranked measurement. The
next case illustrates a separate operation for redundancy grouping. It
does not automatically decide how many groups or variables the
scientific program needs.

### Mathematical interpretation of absolute-correlation redundancy

The redundancy module starts from the processed active columns and
computes their signed Pearson correlation matrix. For nonconstant traits
define $`d_{jl}=1-|r_{jl}|`$. The dissimilarity is zero for perfectly
positive or negative correlation and approaches one for zero linear
correlation. This is a convenient symmetric dissimilarity for a
descriptive clustering procedure. It is not a guarantee of a general
metric satisfying every triangle inequality. The algorithm uses
complete-linkage hierarchical clustering, for which the dissimilarity
between two clusters is the maximum pairwise dissimilarity between their
members.

If a dendrogram is cut at height $`1-\tau`$ with a desired minimum
absolute correlation $`\tau`$, then all pairs within any nonsingleton
cluster formed below that height satisfy $`d_{jl}\le 1-\tau`$, or
equivalently $`|r_{jl}|\ge\tau`$, up to numerical roundoff. This
property follows from the complete-linkage merge rule: a cluster merge
below the cut is allowed only when the maximum cross-cluster
dissimilarity is below the cut, and the constituent clusters already
satisfy the within-cluster property. The implementation additionally
checks the minimum absolute correlation within each group after cutting
the tree.

The property is stronger than merely requiring a chain of pairwise high
correlations. It also means that not every pair above the threshold must
end up in the same group. Overlapping sets of highly correlated
variables can require a partition choice because the tree must assign
each variable to one group. Complete linkage avoids joining an entire
chain when its endpoints are weakly correlated, but it cannot represent
all possible overlapping cliques as disjoint groups. A researcher should
inspect the full signed correlation matrix and the group partition
rather than assume every high-correlation pair is captured by group
membership.

#### Signed versus absolute relationships

Using absolute correlation treats a strong negative association as a
high-similarity relation for the purpose of screening potential linear
redundancy. This is useful when two traits encode the same empirical
contrast in opposite directions. However, biological equivalence does
not follow. Two measurements can be negatively related because they
represent a trade-off between different physiological processes. A
strong sample correlation can also be driven by a common treatment, time
trend, spatial gradient or shared measurement artifact. Removing one
variable solely because its absolute correlation is high can erase
scientific information about the mechanism or confound an intervention
study. The function retains the signed matrix so that the analyst can
inspect the direction of the association.

Linear correlation is only one measure of redundancy. A deterministic
nonlinear relationship may have modest Pearson correlation, and two
measurements that are highly linearly correlated in the observed range
may diverge outside that range. In a compositional dataset, constraints
can create correlations that depend on the chosen log-ratio
representation. In a repeated-measures study, pooling units can generate
correlations driven by between-unit effects rather than within-unit
relationships. The exact redundancy module operates on the fitted
processed columns of the declared classical geometry; it does not
automatically diagnose these alternative sources of association or
remove nonlinear dependencies. The scientific context must determine
whether the correlation screen is appropriate.

### Case B. Redundancy in soil measurements and a constructed nontransitive chain

The following signed correlation heatmap for G08 provides the input to
the redundancy algorithm. Inspect both positive and negative
relationships, because the group distance uses absolute values. The
diagonal entries are one for nonconstant variables, but diagonal
self-correlation is not a pairwise redundancy decision. The minimum
correlation reported for a singleton group is undefined, not one; there
is no distinct within-group pair to summarize.

![G08: redundancy screening input. Absolute correlations define the
linkage distance, but preserve the signed matrix for interpretation.
Independent Python reference, not an executed pcaLab
result.](figuresR06/v22_02.svg)

G08: redundancy screening input. Absolute correlations define the
linkage distance, but preserve the signed matrix for interpretation.
Independent Python reference, not an executed pcaLab result.

Consider a constructed three-variable correlation matrix

``` math
R=\begin{pmatrix}1&0.8&0.3\\0.8&1&0.8\\0.3&0.8&1\end{pmatrix}.
```

This matrix is positive definite: its determinant is 0.014 and its
leading principal minors are positive. Both pairs A–B and B–C satisfy a
minimum absolute correlation threshold of 0.75, whereas A–C does not. A
single-linkage procedure could join all three through the common middle
variable because the minimum cross-group distance is small. Complete
linkage cannot form the three-member group below the corresponding
height 0.25, because the A–C dissimilarity is 0.70. A tie between the
A–B and B–C initial distances can determine which pair merges first.
Neither possible two-member cluster violates the threshold. The example
demonstrates a property of the algorithm, not a fitted result for G08.

![A high-correlation chain is not a clique. Constructed PSD correlation
matrix; A–B and B–C are high, A–C is low. Ties may change which pair
merges. Independent Python reference, not an executed pcaLab
result.](figuresR06/v22_03.svg)

A high-correlation chain is not a clique. Constructed PSD correlation
matrix; A–B and B–C are high, A–C is low. Ties may change which pair
merges. Independent Python reference, not an executed pcaLab result.

\
`r6`` ``<-`` `[`pca_variable_redundancy`](https://wep69.github.io/pcaLab/reference/pca_variable_redundancy.md)`(``f8``,``1``:``2``,threshold``=``.60``,criterion``=``"contribution"``)`\
`r9`` ``<-`` `[`pca_variable_redundancy`](https://wep69.github.io/pcaLab/reference/pca_variable_redundancy.md)`(``f8``,``1``:``2``,threshold``=``.90``,criterion``=``"consensus"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``r6``$``groups``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``r9``$``membership``)`\
`for`` ``(``res`` ``in`` `[`list`](https://rdrr.io/r/base/list.html)`(``r6``,``r9``)``)`` ``{`\
`  ``group`` ``<-`` ``res``$``groups`\
`  `[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``group``$``min_abs_correlation``[``group``$``n_variables``>``1``]`` ``>=`` ``res``$``threshold``-``1e-10``)``)`\
`}`\
`C`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``.8``,``.3``,``.8``,``1``,``.8``,``.3``,``.8``,``1``)``,``3``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``LETTERS``[``1``:``3``]``,``LETTERS``[``1``:``3``]``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`min`](https://rdrr.io/r/base/Extremes.html)`(`[`eigen`](https://rdrr.io/r/base/eigen.html)`(``C``,symmetric``=``TRUE``,only.values``=``TRUE``)``$``values``)``>``0``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`cutree`](https://rdrr.io/r/stats/cutree.html)`(`[`hclust`](https://rdrr.io/r/stats/hclust.html)`(`[`as.dist`](https://rdrr.io/r/stats/dist.html)`(``1``-`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``C``)``)``,method``=``"complete"``)``,h``=``.25``)``)`

Within each group, the package designates the variable with the best
rank under the chosen criterion as the representative. The original
variable order breaks exact ties. This rule is deterministic and
reproducible, but it does not encode laboratory precision, sampling cost
or the consequences of removing a measurement. If two correlated assays
have similar ranks, an agronomist might prefer the more reliable or
affordable assay even if it is not the automatic representative. Such a
decision should be recorded as an external scientific choice rather than
achieved by altering the input variable order silently. For a singleton,
that variable is its own representative. Constants are excluded from
correlation clustering, while remaining visible in the fitted data
contract and relevant metric tables.

A redundancy threshold should be selected as a scientific tolerance for
linear association, not tuned to force a desired number of retained
variables. Comparing a few prespecified thresholds can reveal whether
the grouping is sensitive to a small change in the minimum correlation.
A group may split when the threshold increases; a partition from a fixed
complete-linkage tree is nested as the cut height decreases. The
representative can change when a group splits, even if the original
ranking stays unchanged. If the fit is recomputed after deleting
variables, the geometry and ranking can change substantially because the
covariance matrix has a different active set. That refit is a new
analysis, not the same screening result. Validate its representation of
the original scientific targets, including any variables no longer
measured.

A practical design for an assay-reduction study is to define a candidate
panel from training data using the ranking and redundancy procedure,
then assess it on independent observations. The evaluation could compare
reconstruction of held-out traits, prediction of an independently
measured response, classification of a predefined soil property or
preservation of a treatment contrast. The target must be stated in
advance. Recomputing the panel on the entire dataset before assessing
performance on a held-out subset would leak information. Choose the
panel within training, retain all assay labels for evaluation, and
repeat the selection within each outer training split if estimating the
performance of the selection algorithm. Chapter 18 explains the
difference between complete-row reconstruction and genuinely withheld
information. A high correlation in the training matrix is not, by
itself, evidence that one assay can accurately substitute for another in
new sites.

### Case C. Descriptive consensus across individual plots and treatment profiles

The cross-fit consensus function compares variable summaries from a
common source experiment. In G02, the individual fit uses 30 plot
observations while the arithmetic-mean fit uses five treatment profiles.
The four active variables have identical ordered identifiers in both
fits. Both are standardized within their respective levels and retain
the first two positive axes. The fitted means do not constitute a second
independent experiment. They are derived from the same plots and
therefore share information with the individual fit. Treating their
agreement as statistical replication would be incorrect.

The function calculates the within-fit consensus rank defined earlier
for each fitted level. If there are $`L`$ fitted analyses, denote the
rank of variable $`j`$ in fit $`l`$ by $`R_{jl}`$. The across-fit score
is the arithmetic mean $`\bar R_j=L^{-1}\sum_l R_{jl}`$ and the final
rank orders these scores ascending. The range from best to worst rank
describes disagreement across the declared fits. A separate selected
fraction is the proportion of fitted analyses in which the variable
passes the specified Ovalles–Collins cutoff on at least one chosen axis:

``` math
G_j(c)=\frac1L\sum_{l=1}^{L}\mathbf{1}\{a_{jl}^{\max}>c\}.
```

This fraction counts fitted analyses. It is not a probability of
selection under resampling, and the fits are not assumed to be
independent. For two fits, a fraction of one means both analyses
selected the variable; a fraction of 0.5 means one of the two selected
it. It does not imply a 50 percent sampling probability. The cutoff
affects this selection-fraction summary, whereas the within-fit
consensus rank uses the continuous persistence interval rather than the
particular cutoff. Changing the cutoff can therefore change the selected
fractions without changing the consensus ranks on unchanged fits and
selected axes. That behavior is expected from the implementation.

| trait | individual rank | means rank | mean rank | selected fraction at .60 |
|-------|-----------------|------------|-----------|--------------------------|
| V1    | 2.00000         | 1.00000    | 1.50000   | 1.00000                  |
| V2    | 3.00000         | 3.00000    | 3.00000   | 1.00000                  |
| V3    | 1.00000         | 2.00000    | 1.50000   | 1.00000                  |
| V4    | 4.00000         | 4.00000    | 4.00000   | 0.50000                  |

![G02: cross-level descriptive consensus. Equal weight per fit,
identical variables, two selected axes. No alignment or probabilistic
interpretation. Independent Python reference, not an executed pcaLab
result.](figuresR06/v22_04.svg)

G02: cross-level descriptive consensus. Equal weight per fit, identical
variables, two selected axes. No alignment or probabilistic
interpretation. Independent Python reference, not an executed pcaLab
result.

The independent G02 calculation assigns within-fit ranks two and one to
V1 in the individual and means fits, and ranks one and two to V3. Their
mean ranks tie at 1.5. V2 is third in both fits, and V4 is fourth in
both. At cutoff 0.60 three variables pass in both fitted analyses, while
V4 passes in one. These unitless variable labels must remain generic:
the dataset is a benchmark teaching fixture and does not represent named
nutrients or physical traits. The numerical agreement of ranks provides
descriptive evidence about the two fitted geometries, not evidence of
the statistical significance of treatment effects.

\
`g2`` ``<-`` ``read_r06``(``"G02"``)`\
`X2`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``g2``[`[`c`](https://rdrr.io/r/base/c.html)`(``"V1"``,``"V2"``,``"V3"``,``"V4"``)``]``)`\
`meta`` ``<-`` ``g2``[`[`c`](https://rdrr.io/r/base/c.html)`(``"observation_id"``,``"trt"``,``"block"``)``]`\
`d2`` ``<-`` `[`pca_data`](https://wep69.github.io/pcaLab/reference/pca_data.md)`(``X2``,observation_id``=``meta``$``observation_id``,metadata``=``meta``)`\
`g`` ``<-`` `[`pca_design`](https://wep69.github.io/pcaLab/reference/pca_design.md)`(``d2``,``"trt"``,``"block"``,design``=``"RCBD"``)`\
`i`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d2``,``g``,level``=``"individual"``,scale``=``TRUE``,ncomp``=``2``)`\
`m`` ``<-`` `[`pca_experiment`](https://wep69.github.io/pcaLab/reference/pca_experiment.md)`(``d2``,``g``,level``=``"means"``,scale``=``TRUE``,ncomp``=``2``)`\
`co60`` ``<-`` `[`pca_variable_consensus`](https://wep69.github.io/pcaLab/reference/pca_variable_consensus.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual``=``i``,means``=``m``)``,``1``:``2``,cutoff``=``.60``)`\
`co70`` ``<-`` `[`pca_variable_consensus`](https://wep69.github.io/pcaLab/reference/pca_variable_consensus.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``individual``=``i``,means``=``m``)``,``1``:``2``,cutoff``=``.70``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``co60``$``ranking``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``co60``$``detail``)``; `[`print`](https://rdrr.io/r/base/print.html)`(``co60``$``rank_matrix``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`identical`](https://rdrr.io/r/base/identical.html)`(``co60``$``rank_matrix``,``co70``$``rank_matrix``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``!``co70``$``selection_matrix`` ``|`` ``co60``$``selection_matrix``)``)`

The within-fit rank matrix should remain unchanged when only the cutoff
used for the selected fraction changes. The stricter selection matrix
must be nested within the less strict one for identical geometries and
axes. These are useful local invariant checks. The function does not
match component directions across fits. It compares variable summaries
over common selected indices. If the meaning of PC1 changes between the
individual and mean fits, an axis-specific comparison needs an explicit
alignment or subspace analysis. The cross-fit rank summary avoids
claiming that identically numbered axes are scientifically identical,
but it still depends on the chosen retained set in each fit. Report the
common axis indices and the different fitted levels clearly.

Adding another fitted level, such as weighted means or adjusted means,
changes the list of equal-weight analyses and may change the consensus.
It does not automatically improve statistical reliability. A weighting
scheme for the cross-fit aggregation would require a scientific
rationale and is not part of the current equal-fit implementation.
Repeating one fit under several labels could arbitrarily increase its
influence. If a research question specifically concerns among-treatment
variation, the adjusted or arithmetic profile fit may be the primary
target, and the other fits can be treated as sensitivity analyses rather
than equal scientific evidence. The package’s descriptive aggregation
provides a transparent summary, while the investigator remains
responsible for the target and weighting policy.

#### Negative cases and implementation boundaries

The function requires a uniquely named nonempty list of fits. Multiple
fits must originate from identical original experimental data and design
objects, and the active variable order must match. A single
nonexperimental classical correlation fit can be summarized, but
combining unrelated observational datasets is not the implemented
multi-fit consensus contract. A scientist comparing different seasons or
sites with independently sampled populations needs an explicit
harmonization procedure and a statistical model for between-environment
variation. A superficial match of column names does not guarantee
matching units, assay calibration or scientific targets.

The rank function marks undefined communalities for constant traits, and
persistence and consensus require valid correlation geometry. The
redundancy function imposes a maximum variable count before constructing
the dense correlation matrix. For a very high-dimensional phenotyping
dataset, this is a computational and memory boundary; a dense matrix
grows quadratically with the number of active columns. A future scalable
method could screen candidate neighborhoods or use blockwise
calculations, but such an extension would need to preserve and validate
the intended group property. Do not simply raise the guard to an
arbitrary value and assume the available memory or resulting method is
adequate. Review the active feature set, the scientific question, and
the computational resources.

#### A worked panel decision under conflicting scientific criteria

Consider a monitoring project with four hypothetical measurements A, B,
C and D. Assume a descriptive ranking puts A first, B second, C third
and D fourth, while a redundancy screen places A and B in one group and
leaves C and D as singletons. The software identifies A as the
representative of the first group. If the budget supports three
measurements, choosing representatives yields A, C and D. This differs
from simply choosing the top three ranks, which would yield A, B and C.
The distinction follows from the objective: the representative rule
seeks one member from each detected redundant group, whereas the rank
rule favors the largest metric values without regard to coverage of
different empirical contrasts. Neither rule is an optimal decision
unless its objective matches the scientific program.

Suppose B is substantially cheaper and has better repeatability than A
under the laboratory protocol, but has a slightly lower contribution
rank. The research team might choose B rather than A for the monitoring
panel. This is an explicit decision incorporating scientific
considerations not encoded in the original rank. Do not change the
source variable order or overwrite the package’s representative flag to
conceal the departure. Preserve the original result, record the chosen
representative and its reason in a separate decision table, and evaluate
the new panel. If A and B measure distinct physiological processes
despite high absolute sample correlation, both may be scientifically
mandatory. The redundancy grouping should then be treated as a warning
about the observed covariance rather than as a command to remove one. A
clear record distinguishes the automated descriptive screen, the
domain-based constraints and the final panel.

A downstream predictive assessment can quantify a different aspect of
the decision. Suppose the target is to predict an independently measured
crop response from the chosen soil panel. Use a training sample to learn
the PCA geometry, calculate the ranks and groups, select the panel under
the stated constraints, and fit the predictive model. A reserved
evaluation sample supplies the outcome and chosen active measurements.
Compare error with that of a reference model using the full panel and
with a simple baseline. Report the cost reduction and prediction
uncertainty separately. A panel with similar prediction error may still
fail to represent an important soil process that was not captured by the
prediction target. Conversely, a panel that preserves the fitted PCA
geometry may not predict the outcome well. The evaluation therefore
needs to reflect the purpose of the panel rather than use a generic
claim of variable-selection accuracy.

#### Cross-level consensus is not the same as stability across environments

A genotype trial may be repeated across environments or seasons. The
same trait names may occur in each environment, but the measurement
conditions, population variation, design and target profiles can differ.
A rank comparison across such environments is scientifically
interesting, yet it is not the multiple-fit contract of
[`pca_variable_consensus()`](https://wep69.github.io/pcaLab/reference/pca_variable_consensus.md)
unless the fits share the identical original experimental data and
design required by the implementation. A separate multi-environment
study should harmonize units and definitions, declare how environments
are weighted, and assess whether their PCA subspaces have comparable
scientific meaning. It might estimate ranks or variable summaries for
each environment and analyze their distribution under an appropriate
hierarchical design. Simply concatenating incompatible fitted objects or
stripping their source contracts to circumvent the check does not
establish comparability.

Even within a single experiment, adjusted means may target different
marginal grids if the fitted formulas or weighting policies differ. An
across-level summary can report disagreement, but the mean rank
implicitly gives each included fit equal influence. If the primary
scientific question is treatment comparison adjusted for block, the
adjusted profile fit may deserve primary interpretation. The individual
fit can then be reported as a sensitivity view rather than equally
weighted evidence. This is a question about scientific estimands, not a
defect in the arithmetic mean of ranks. The function exposes its
equal-weight policy and does not infer optimal weights from the data. A
researcher can decide not to use the consensus as a final selection
criterion and instead present the rank matrix and each level’s metrics.
This preserves the information about agreement without introducing an
unjustified composite decision.

Finally, if an analyst wants uncertainty in the grouping itself rather
than in individual ranks, a separate resampling procedure is needed. In
each scientifically eligible draw, recalculate the intended geometry and
correlation matrix, group the variables under the fixed threshold, and
record which pairs co-occur in a group. The denominator for a
co-occurrence fraction must reflect the draws in which both variables
and the grouping are eligible. Group labels can be permuted across
draws, so matching numeric cluster labels directly is generally not
meaningful. Pairwise co-membership avoids that label issue. The current
redundancy routine is a deterministic descriptive grouping of one fit;
this conceptual extension is not a claim of an implemented
variable-group bootstrap. The later clustering and bootstrap chapters
discuss related distinctions for clustering observations. A publication
should identify explicitly whether uncertainty concerns ranks, selection
flags, pairwise correlation estimates or group membership, because each
is a different statistical quantity.

### Exercises with worked solutions

**Exercise 1.** A variable captures 0.7 units of standardized variance
and the selected roots sum to 3.5. Calculate its weighted subspace
contribution and communality. Does ranking both values as independent
criteria add evidence?

**Solution.** The weighted share is $`100(0.7)/3.5=20`$ percent and
communality is 0.7. In correlation PCA they are proportional across
variables, so ranking both separately double-counts the same ordering.
The quantities still convey different denominators.

**Exercise 2.** Four variables have persistence values 1, 1, 0.5 and 0.
Their weighted contribution ranks are 2, 1, 4 and 3. Find the within-fit
consensus scores and ranks.

**Solution.** Persistence ranks are 1.5, 1.5, 3 and 4. Averaging with
the contribution ranks gives 1.75, 1.25, 3.5 and 3.5. Ordering the
averages gives ranks 2, 1, 3.5 and 3.5. The tied third and fourth scores
should not be given artificial distinct ranks.

**Exercise 3.** Variables A and B have correlation minus 0.93; B and C
have correlation 0.91; A and C have absolute correlation 0.70. At
threshold 0.90, can all three be in one complete-linkage group?

**Solution.** No. Although two pairs meet the absolute-correlation
threshold, the A–C pair fails. Complete linkage requires every
within-group pair to meet the threshold, up to roundoff. This
hypothetical set of correlations need not correspond to a valid
correlation matrix; the grouping conclusion is conditional on the stated
dissimilarities. A real analysis must also check the matrix and the data
from which it was derived.

**Exercise 4.** In three fits derived from the same experiment a
variable has within-fit consensus ranks 1, 3 and 2 and passes the cutoff
in two fits. Calculate its mean rank and selected fraction. Is the
fraction a bootstrap frequency?

**Solution.** The mean rank is two and the selected fraction is two
thirds. They describe the declared fits. The fits are not independent
resamples; the fraction is not a bootstrap selection frequency,
confidence level or p-value. For sampling uncertainty use an appropriate
explicit plan and eligible draws.

**Exercise 5.** A team selects a five-assay panel by ranking and
redundancy screening on all observations, then reports a prediction
error on a held-out subset using that panel. Identify the leakage and
propose a correction.

**Solution.** The panel was selected using information from the held-out
subset, so the evaluation is no longer independent of the selection
procedure. Select the panel inside each training split, learning scaling
and any other preprocessing there. Evaluate on held-out units using the
frozen panel and transformation. If a final panel is chosen after
comparing alternatives, assess its performance on a genuinely untouched
evaluation set or a properly nested protocol.

### Reporting, limitations and further study

Report the scientific target, active matrix, preprocessing, fitted
level, selected positive axes, numeric ranking metrics, tie rule and
exact criterion. If grouping is used, give the absolute correlation
threshold, complete-linkage dissimilarity, signed correlation matrix or
a suitable summary, and the minimum correlation within each nonsingleton
group. Explain how representatives were chosen and document any
departure from the automatic rank-based representative. Do not delete
raw data or claim the retained variables are universally sufficient. For
cross-fit consensus, identify each fitted level, its derivation from the
common source, the equal-fit weighting, and the difference between rank
disagreement and selected fractions. Report any sensitivity to the
cutoff or to plausible fitted levels.

A useful next step is to compare the proposed reduced panel with the
original active set under a prespecified external objective. For a
descriptive study, this might involve comparing projection residuals and
representation of important supplementary traits. For prediction, it
might involve assessment on new experimental units or sites. For
inference, it would involve the appropriate treatment contrast and
sampling or randomization model. The current functions do not perform
those tasks automatically. Their value lies in exposing transparent
descriptive quantities that can inform scientifically defensible
decisions. See Jolliffe and Cadima (2016) for PCA foundations, Ovalles
and Collins (1988) and chapter 21 for the historical selection rule and
its extension, and chapter 23 for the distinction between a
fitted-analysis fraction and resampling uncertainty. The independent
figures in this chapter illustrate the sample-specific calculations;
they are not an executed software validation or a real agronomic
recommendation.

### Reading path

For the mathematical background see Jolliffe and Cadima (2016). For the
broader package workflow see
`v02-classical-preprocessing-interpretation` and the integrated
tutorial. The package’s bibliography
(`system.file("references", "REFERENCES.bib", package="pcaLab")`)
provides additional reading.

### References

Jolliffe, I. T., & Cadima, J. (2016). Principal component analysis: a
review and recent developments. *Philosophical Transactions of the Royal
Society A*, 374, 20150202.
[DOI](https://doi.org/10.1098/rsta.2015.0202).

Ovalles, F. A., & Collins, M. E. (1988). Variability of Northwest
Florida Soils by Principal Component Analysis. *Soil Science Society of
America Journal*, 52, 1430–1435.
[DOI](https://doi.org/10.2136/sssaj1988.03615995005200050042x).
