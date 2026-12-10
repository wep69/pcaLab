from pathlib import Path
import re,csv,json,hashlib,sys,collections
P=Path(sys.argv[1]); O=Path(sys.argv[2]);O.mkdir(parents=True,exist_ok=True)
exports=re.findall(r'^export\(([^)]+)\)',(P/'NAMESPACE').read_text(),re.M)
# Rd balanced blocks, including nested R braces and Rd wrappers.
def block(s,k):
 m=re.search(r'\\'+k+r'\{',s);assert m,k
 i=m.end();depth=1;j=i
 while j<len(s):
  if s[j]=='\\' and j+1<len(s) and s[j+1] in '{}%\\':j+=2;continue
  if s[j]=='{':depth+=1
  if s[j]=='}':
   depth-=1
   if depth==0:return i,j,s[i:j]
  j+=1
 raise ValueError(k)
def csvout(name,rows):
 with (O/name).open('w',newline='',encoding='utf-8') as f:
  w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
# Existing cases are retained unless a specific misleading example is corrected.
agr='''ex <- pca_example_agronomy(seed = 12)
md <- transform(ex$metadata, observation_id = rownames(ex$data))
d <- pca_data(ex$data, metadata = md)
g <- pca_design(d, "treatment", block = "block", design = "RCBD")'''
boot='''f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f, "iid", confirm = TRUE),
                                  nboot = 12, seed = 42))'''
add={
'pca_cluster_hierarchical': '# Synthetic agronomy: different active units, not equivalent partitions.\n'+agr+'\ni <- pca_experiment(d, g, level = "individual", ncomp = 2)\nm <- pca_experiment(d, g, level = "means", ncomp = 2)\npca_cluster_hierarchical(i, k = 3)\npca_cluster_hierarchical(m, k = 3)',
'pca_cluster_partition': '# Cluster treatment means rather than plots; keep the two targets separate.\n'+agr+'\nm <- pca_experiment(d, g, level = "means", ncomp = 2)\npca_cluster_partition(m, k = 2, seed = 42)',
'pca_3d_data': '# Three retained axes of six synthetic treatment profiles.\n'+agr+'\nm <- pca_experiment(d, g, level = "means", ncomp = 3, scale = TRUE)\npca_3d_data(m, "experimental", view = "combined", links = TRUE)',
'pca_plot_3d': '# Supplementary plot-level points on the treatment-mean geometry.\nif (requireNamespace("plotly", quietly = TRUE)) {\n'+ '\n'.join('  '+x for x in (agr+'\nm <- pca_experiment(d, g, level = "means", ncomp = 3, scale = TRUE)\npca_plot_3d(m, "experimental", view = "combined", links = TRUE)').splitlines())+'\n}',
'pca_plot_3d_static': '# Same geometry, static alternatives for print without WebGL.\nif (requireNamespace("ggplot2", quietly = TRUE)) {\n'+ '\n'.join('  '+x for x in (agr+'\nm <- pca_experiment(d, g, level = "means", ncomp = 3, scale = TRUE)\npca_plot_3d_static(m, "experimental", view = "combined", links = TRUE)').splitlines())+'\n}',
'pca_oc_plot_data': '# Bootstrap support and selection frequency; tiny B is only a smoke example.\n'+boot+'\no <- pca_boot_oc(a, cutoffs = c(.50, .60, .70), min_valid = 2, min_fraction = 0)\npca_oc_plot_data(o, "frequency")\npca_oc_plot_data(o, "eligibility", cutoff = .60)',
'pca_plot_oc': '# Conditional selection frequency, not a p-value or posterior probability.\nif (requireNamespace("ggplot2", quietly = TRUE)) {\n'+ '\n'.join('  '+x for x in (boot+'\no <- pca_boot_oc(a, cutoffs = c(.50, .60, .70), min_valid = 2, min_fraction = 0)\npca_plot_oc(o, "frequency")').splitlines())+'\n}',
'pca_variable_plot_data': '# Conditional interval and eligibility views, using a small demonstration B.\n'+boot+'\nb <- pca_boot_variable_metrics(a, min_valid = 2, min_fraction = 0)\npca_variable_plot_data(b, "dot", metric = "contribution_pct")\npca_variable_plot_data(b, "eligibility")',
'pca_plot_variable': '# Original contributions plus conditional bootstrap intervals.\nif (requireNamespace("ggplot2", quietly = TRUE)) {\n'+ '\n'.join('  '+x for x in (boot+'\nb <- pca_boot_variable_metrics(a, min_valid = 2, min_fraction = 0)\npca_plot_variable(b, "dot", metric = "contribution_pct")').splitlines())+'\n}',
'pca_cluster_consensus': '''# Explicit presence differs from available assignments; retain pair support.
p <- cbind(c(1, 1, NA), c(2, 2, 0))
present <- matrix(TRUE, nrow = 3, ncol = 2)
a <- pca_cluster_consensus(p, present = present, min_pair_count = 2)
stopifnot(a$grouped_counts[1, 2] == 2,
          a$consensus_matrix[1, 2] == 1,
          is.na(a$consensus_matrix[1, 3]))''',
'pca_boot_plan': '''# Negative control: a sampling design must be explicitly confirmed.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
rejected <- try(pca_boot_plan(f, "iid", confirm = FALSE), silent = TRUE)
stopifnot(inherits(rejected, "try-error"))''',
'pca_validate_data': '''# Reject a duplicated observation key rather than silently merging rows.
x <- matrix(1:8, nrow = 4)
d <- pca_data(x, observation_id = letters[1:4])
d$metadata$observation_id[2] <- d$metadata$observation_id[1]
stopifnot(inherits(try(pca_validate_data(d), silent = TRUE), "try-error"))''',
'pca_validate_design': '''# Negative control: a metadata table omitting one known observation.
m <- data.frame(observation_id = letters[1:4], trt = rep(1:2, 2))
d <- pca_design(m, "trt")
stopifnot(inherits(try(pca_validate_design(d, m[-1, ]),
                      silent = TRUE), "try-error"))''',
'pca_export_batch': '''# Collision is logged; a subsequent valid item is still attempted.
if (requireNamespace("ggplot2", quietly = TRUE)) {
  p <- pca_plot(pca_fit(iris[, 1:4], ncomp = 2), "scree")
  d <- tempfile(); dir.create(d)
  pca_export_batch(list("existing.pdf" = p), d)
  pca_export_batch(list("existing.pdf" = p, "new.pdf" = p), d)
  unlink(d, recursive = TRUE)
}''',
'pca_graphic_audit': '''# Header-level negative control, independent of a graphics backend.
f <- tempfile(fileext = ".pdf")
writeLines("not a PDF", f)
stopifnot(!pca_graphic_audit(f)$signature_ok)
unlink(f)''',
'pca_example_agronomy': '''# Use synthetic treatment means; metadata are supplementary.
ex <- pca_example_agronomy(seed = 7)
md <- transform(ex$metadata, observation_id = rownames(ex$data))
d <- pca_data(ex$data, metadata = md)
g <- pca_design(d, "treatment", block = "block", design = "RCBD")
pca_experiment(d, g, level = "means", ncomp = 2, scale = TRUE)''',
'pca_boot_control': '''# Apply a sequential memory-saving specification to a small refit job.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
ctl <- pca_boot_control(workers = 1, batch_size = 2)
pca_boot_design(pca_boot_plan(f, "iid", confirm = TRUE),
                nboot = 5, seed = 42, control = ctl)$ledger''',
'pca_broken_stick': '''# Compare observed proportions with the reference at the same dimension.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 4)
cbind(observed = f$eigenvalues / sum(f$eigenvalues),
      reference = pca_broken_stick(4))''',
'pca_diagnose': '''# Synthetic agronomy: inspect diagnostic extremes without deleting plots.
ex <- pca_example_agronomy(seed = 7)
f <- pca_fit(ex$data, scale = TRUE, ncomp = 2)
head(pca_diagnose(f))''',
'pca_fit': '''# Synthetic agronomy with heterogeneous physical units.
ex <- pca_example_agronomy(seed = 7)
fa <- pca_fit(ex$data, scale = TRUE, ncomp = 2)
summary(fa)''',
'pca_capabilities': '''# Select an available engine before dispatching an analysis.
caps <- pca_capabilities()
if (any(caps$method == "classical" & caps$available)) {
  pca_fit(iris[, 1:4], method = "classical", ncomp = 2)
}''',
}
# source pca_boot_design signature supports control; confirm direct contract below.
replace={'pca_test': [('pca_test(fit, nperm = 19, adjust = "holm", seed = 7)$axes','pca_test(fit, nperm = 19, adjust = "holm", seed = 7)$variable_correlation_q')], 'pca_cluster_stability': [('method="hclust",k=2,nboot=5)','method="hclust",k=2,nboot=5,seed=2)'),('method="dbscan",eps=.5,nboot=5)','method="dbscan",eps=.5,nboot=5,seed=3)')]}
# Use direct source locations, update the corresponding roxygen block only.
files={}
for r in sorted((P/'R').glob('*.R')):
 for fn in re.findall(r'^([\w.]+)\s*<-\s*function\s*\(',r.read_text(),re.M):
  if fn in exports:files[fn]=r
assert set(files)==set(exports)
old={fn:block((P/'man'/f'{fn}.Rd').read_text(),'examples')[2] for fn in exports}
changes=[]
for fn in exports:
 if fn not in add and fn not in replace:continue
 rd=P/'man'/f'{fn}.Rd';s=rd.read_text();i,j,ex=block(s,'examples');new=ex
 for a,b in replace.get(fn,[]):assert a in new,(fn,a);new=new.replace(a,b)
 if fn in add:new=new.rstrip()+'\n\n'+add[fn]+'\n'
 rd.write_text(s[:i]+new+s[j:]);r=files[fn];rs=r.read_text();m=re.search(r'^'+re.escape(fn)+r'\s*<-\s*function\s*\(',rs,re.M);assert m
 lines=rs[:m.start()].splitlines(keepends=True);start=len(lines)
 while start and lines[start-1].startswith("#'"):start-=1
 prefix=''.join(lines[:start]);doc=''.join(lines[start:]);assert doc,fn
 if "#' @examples" not in doc:doc=doc.replace("#' @export", "#' @examples\n#' @export",1)
 # Preserve other documentation fields; replace entire examples section with audited Rd version.
 a=doc.index("#' @examples");b=re.search(r"^#' @(?!examples\b)\w+",doc[a+len("#' @examples"):],re.M);end=a+len("#' @examples")+b.start() if b else len(doc)
 # Rd literal escapes are rarely used here. Roxygen @examples needs literal R code and dontrun tags.
 x=new.strip('\n');x=re.sub(r'\\([%{}\\])',r'\1',x)
 doc=doc[:a]+"#' @examples\n"+''.join("#'"+(' '+l if l else '')+'\n' for l in x.splitlines())+doc[end:]
 r.write_text(prefix+doc+rs[m.start():]);changes.append({'function':fn,'Rd':rd.name,'R':r.name,'added_case':fn in add,'corrected_existing':fn in replace})
# Lexical call extraction with comments and quoted strings ignored. Preserve nested calls separately.
tok=re.compile(r'#[^\n]*|"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|`(?:\\.|[^`\\])*`|[A-Za-z_.][A-Za-z0-9_.]*|\s+|.',re.S)
def calls(s,fn):
 ts=list(tok.finditer(s));out=[]
 for k,m in enumerate(ts):
  if m[0]!=fn:continue
  j=k+1
  while j<len(ts) and ts[j][0].isspace():j+=1
  if j>=len(ts) or ts[j][0]!='(':continue
  dep=0
  for n in range(j,len(ts)):
   z=ts[n][0]
   if z=='(':dep+=1
   elif z==')':
    dep-=1
    if dep==0:
     out.append((s[:m.start()].count('\n')+1,s[m.start():ts[n].end()]));break
 return out
# Identify lexical calls within Rd manual-only wrappers, not all branches guaranteed executable.
def manual_lines(s):
 out=set()
 for m in re.finditer(r'\\(dontrun|donttest)\{',s):
  dep=1;i=m.end()
  while dep and i<len(s):
   if s[i]=='{':dep+=1
   if s[i]=='}':dep-=1
   i+=1
  out.update(range(s[:m.start()].count('\n')+1,s[:i].count('\n')+2))
 return out
# Per-topic contrast descriptions based on the existing code reviewed, not call-count alone.
labels='''pca_3d_data|grouped scores|biplot vectors|cluster membership
pca_adjusted_means|one-way adjusted profiles|covariate adjustment|incomplete block adjustment
pca_aggregate|arithmetic means|weighted observations|equal experimental units
pca_align_draw|correlation-axis match|covariance subspaces|stricter axis-similarity screening
pca_asca|balanced factorial|unbalanced ASCA+|restricted block permutation
pca_asca_scores|default reference|alternative reference term|unbalanced effect
pca_associate|legacy bootstrap summary|descriptive association|permutation inference
pca_attach_design|contract-based fit|attach with explicit original data|reordered metadata
pca_boot|legacy interval and signs|nominal interval sensitivity|covariance refit
pca_boot_align|correlation axes|covariance subspace|stratified mean refit
pca_boot_cluster|k-means refit|hierarchical refit|density refit
pca_boot_control|default controls|parallel/batch settings|compact storage budget
pca_boot_design|iid refit|stratified mean refit|block refit
pca_boot_oc|axis summary|custom cutoff grid and joint variable summary|stratified means
pca_boot_plan|iid observations|stratified means|whole-block sampling
pca_boot_sample|iid identity map|stratified metadata|repeated-unit preservation
pca_boot_variable_metrics|correlation axes|covariance nonconsecutive axes|stratified mean uncertainty
pca_broken_stick|eight-dimensional reference|two-dimensional reference|larger variable space
pca_capabilities|inventory all engines|filter available engines|identify missing backends
pca_cluster|k-means|average Manhattan hierarchy|height cut
pca_cluster_boundary|descriptive covariance ellipse|convex hull|ellipse coverage sensitivity
pca_cluster_compare|compare k-means and hierarchy|alternative indices|density comparison
pca_cluster_consensus|label invariance and reference|noise versus unavailable|unsupported pairs
pca_cluster_density|ordinary DBSCAN|very small radius / noise|HDBSCAN
pca_cluster_evaluate|candidate k-means|nonconsecutive hierarchical k|mixture candidate counts
pca_cluster_fuzzy|baseline membership|PCA score geometry and low fuzzifier|higher fuzzifier
pca_cluster_grid|partitional candidates|hierarchy candidates|density candidates
pca_cluster_hierarchical|Ward score geometry|UPGMA Manhattan|single-linkage height
pca_cluster_labels|group labels|mean labels|supplementary external labels
pca_cluster_partition|k-means|PAM Manhattan|CLARA
pca_cluster_plot_data|score hull|tree coordinates|consensus table
pca_cluster_probabilistic|three-component mixture|two-component score mixture|one-component baseline
pca_cluster_report|k-means candidates|hierarchy candidates|density report
pca_cluster_stability|fixed k-means geometry|fixed hierarchy|density with noise
pca_cluster_validate|partitional metrics|hierarchical distance metrics|density coverage
pca_compare|classical vs weighted|stored rank comparison|classical vs randomized
pca_compare_levels|individual vs means|weighted vs simple means|transformed vs original
pca_cv|candidate ranks|held-out fraction sensitivity|planted rank simulation
pca_data|ordinary observations|keyed metadata|missing-value preservation
pca_design|randomized blocks|repeated observations|incomplete factorial
pca_design_audit|treatment cells|missing block cells|pseudoreplication screening
pca_diagnose|reference diagnostics|reference probability sensitivity|synthetic extreme case
pca_doctor|ordinary data|missingness|heterogeneous units
pca_example_agronomy|inspect synthetic experiment|reproduce seeded experiment|different synthetic draw
pca_experiment|individual profiles|reordered block metadata|repeated-measures profiles
pca_experiment_plot_data|individual hull|combined means/repetitions|score centroid
pca_experiment_scores|ordinary individual scores|block metadata|repeated unit identity
pca_explorer_analyze|ordinary analysis|clustering stage|experimental treatment means
pca_explorer_app|construct without launching|interactive browser session|local headless browser launch
pca_export_batch|single figure|multi-panel figure|multiple destinations
pca_export_figure|vector PDF|multi-panel PDF|raster PNG
pca_export_plot|PNG|PDF|TIFF
pca_export_table|CSV|TSV|Markdown
pca_fit|classical standardized|weighted rows|compositional ILR
pca_graphic_audit|PDF header|PNG pixel dimensions|HTML header
pca_group|descriptive regions|agronomy centroids only|nonleading plane
pca_incremental_finalize|centered streaming fit|standardized rank one|full standardized spectrum
pca_incremental_init|multi-chunk standardized stream|covariance stream|two-variable instrument
pca_incremental_update|first batch|subsequent batch|standardized stream
pca_multiblock|Frobenius weighting|leading singular value weighting|no block normalization
pca_ncomp|multiple criteria|cumulative target|parallel analysis simulation
pca_object_audit|current fit|legacy metadata|incremental fit
pca_oc_plot_data|threshold in contribution units|joint persistence|trajectory grid
pca_oc_sensitivity|default grid|nonconsecutive components|custom cutoffs
pca_ovalles_collins|original cutoff|stricter cutoff|experimental means
pca_parallel|Gaussian null|permutation null|different quantile on simulated data
pca_plot|scree|grouped scores|loading plot
pca_plot_3d|grouped scores|biplot|contribution vectors
pca_plot_3d_static|score projections|biplot projections|correlation loadings
pca_plot_cluster|descriptive ellipse|dendrogram|support matrix
pca_plot_cluster_compare|partition panels|tree panels|distance panels
pca_plot_experiment|individual ellipse|combined mean and plot links|profile graphic
pca_plot_experiment_compare|separate levels|combined views|reordered plane
pca_plot_oc|deterministic threshold|trajectory|persistence
pca_plot_oc_compare|selection comparison|margin comparison|persistence comparison
pca_plot_palette|accessible categories|grayscale|consistent subset mapping
pca_plot_style|single column|double-column grayscale|presentation legend
pca_plot_variable|dot contributions|Pareto|signed loadings heatmap
pca_plot_variable_compare|scaled and raw fits|cos2 heatmap|subspace metrics
pca_preprocess|unit variance|agronomy covariance|transform and omit missing
pca_project_centroids|arithmetic centroid|weighted centroid|nonlinear geometry
pca_project_replicates|simple mean fit|weighted mean fit|transformed mean fit
pca_reconstruct|original scale truncation|processed-scale residual|full rank recovery
pca_report|Markdown output|minimal report|component selection report
pca_report_data|scientific snapshot|teaching profile with rows|Explorer snapshot
pca_report_render|Markdown|HTML|editable DOCX tables
pca_simulate|planted eigenspectrum|case contamination|higher residual noise
pca_stability|nested subspaces|leading direction only|covariance sensitivity
pca_style_plot|single column|grayscale groups|presentation
pca_supplementary|observations and variables|new observations|new variable associations
pca_table|eigenvalues|variable table|scores
pca_teach_app|server without browser|browser launch|explicit local port
pca_teach_biplot|default example|nonleading plane|covariance geometry
pca_teach_eigen|correlation eigenproblem|default two-variable data|covariance eigenproblem
pca_teach_lab_app|construct app|interactive browser launch|explicit local host
pca_teach_lab_data|rotation and rank|mixed units|outliers and cutoff
pca_teach_loadings|default data|standardized contributions|covariance correlations
pca_teach_ncomp|default simulation|planted rank|measured iris data
pca_teach_reconstruction|default error curve|complete correlation geometry|truncated covariance
pca_teach_rotation|arbitrary rotation|identity|right angle
pca_teach_scaling|default comparison|measured variables|unit conversion
pca_teach_scores|default scores|standardized scores|agronomy rank one
pca_teach_svd|standardized iris|default simulation|covariance SVD
pca_teach_variance|default variance grid|coarse grid|fine grid on measured data
pca_test|global axes and variables|disable variable tests|Holm variable adjustment
pca_theme_publication|default publication font|compact figure|presentation typography
pca_tour|grand history|local history|interactive guided tour
pca_tour_compare|compare histories|nonleading reference plane|smaller local rotations
pca_upgrade_fit|current object|legacy schema|incremental object
pca_validate_data|standard contract|explicit observation keys|missing data retained
pca_validate_design|validate contract|reordered metadata|data contract validation
pca_variable_consensus|single-fit ranking|individual versus means|stricter cutoff
pca_variable_metrics|correlation geometry|covariance nonleading axes|constant variable
pca_variable_plot_data|Pareto contributions|cos2 heatmap|redundancy
pca_variable_rank|contribution|persistence|covariance communality
pca_variable_redundancy|default groups|persistence representative|negative correlation
pca_within_between|repeated units|unequal occasions|no between-unit variation'''
L={r.split('|')[0]:r.split('|')[1:] for r in labels.splitlines()};assert set(L)==set(exports),set(exports)^set(L)
rows=[];detail=[]; scripts=O/'examples';scripts.mkdir(exist_ok=True)
for fn in exports:
 ex=block((P/'man'/f'{fn}.Rd').read_text(),'examples')[2];cs=calls(ex,fn);manual=manual_lines(ex);deps=sorted(set(re.findall(r'requireNamespace\(["\']([^"\']+)',ex)));before=len(calls(old[fn],fn))
 assert len(cs)>=3,(fn,cs)
 rows.append(dict(function=fn,case_1=L[fn][0],case_2=L[fn][1],case_3=L[fn][2],before_calls=before,after_calls=len(cs),added_calls=len(cs)-before,manual_only_calls=sum(line in manual for line,_ in cs),optional_guards=';'.join(deps),contrast_type='configuration/workflow' if fn in ['pca_capabilities','pca_example_agronomy','pca_boot_control','pca_explorer_app','pca_teach_app','pca_teach_lab_app','pca_theme_publication','pca_plot_style','pca_plot_palette'] else 'method/input/output or diagnostic contrast',documentation_review='static; runtime pending',extra_case=add.get(fn,'').split('\n')[0].lstrip('# ')))
 for n,(line,expr) in enumerate(cs,1):detail.append(dict(function=fn,call=n,line_in_examples=line,expression=expr,execution='manual_only_or_donttest' if line in manual else 'automatic_candidate',runtime='not_run'))
 # Reading-only source extracts retain wrappers as comments, not batch scripts.
 (scripts/(fn+'.txt')).write_text(ex.strip()+'\n')
csvout('contrast_inventory.csv',rows);csvout('call_inventory.csv',detail);csvout('changes_09E2.csv',changes)
summary=dict(functions=len(exports),original_calls=sum(x['before_calls'] for x in rows),updated_calls=sum(x['after_calls'] for x in rows),manual_only_calls=sum(x['manual_only_calls'] for x in rows),topics_at_least_three=sum(x['after_calls']>=3 for x in rows),modified_topics=len(changes),optional_topics=sum(bool(x['optional_guards']) for x in rows),workflow_only_or_config_topics=sum(x['contrast_type']=='configuration/workflow' for x in rows),runtime='not_run')
(O/'audit_examples.json').write_text(json.dumps(summary,indent=2));print(summary)
