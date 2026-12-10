# Snapshot-based reporting. No model refitting, uploaded-code evaluation or raw-data export.
.pca_report_switch <- function(x,name) {
  if(!is.logical(x)||length(x)!=1L||is.na(x)) .pca_stop(name," must be TRUE or FALSE.")
  x
}
.pca_report_int <- function(x,name,lo,hi) {
  if(!is.numeric(x)||is.complex(x)||length(x)!=1L||!is.finite(x)||x!=floor(x)||x<lo||x>hi) .pca_stop("Invalid ",name,".")
  as.integer(x)
}
# Escape Markdown punctuation, including pipe separators and backslashes.
.pca_report_literal <- function(x,limit=160L) {
  x<-as.character(x); if(!length(x)) return(character()); x[is.na(x)]<-"NA"
  x<-gsub("[[:cntrl:]]"," ",enc2utf8(x))
  x<-ifelse(nchar(x)>limit,paste0(substr(x,1L,limit)," [truncated]"),x)
  vapply(strsplit(x,"",fixed=TRUE),function(z) {
    punct<-z %in% strsplit("!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~","",fixed=TRUE)[[1L]]
    paste0(ifelse(punct,paste0("\\",z),z),collapse="")
  },character(1),USE.NAMES=FALSE)
}
.pca_report_kv <- function(x) data.frame(parameter=names(x),value=vapply(x,function(z) {
  if(is.null(z)||!length(z)) return("Not specified")
  paste(as.character(z),collapse=", ")
},character(1)),row.names=NULL,stringsAsFactors=FALSE)
.pca_report_table_md <- function(d,max_rows,digits) {
  if(!nrow(d)||!ncol(d)) return(c("No rows available.",""))
  n<-nrow(d); d<-utils::head(d,max_rows); p<-ncol(d)
  fmt<-function(z) {
    if(is.numeric(z)&&!is.complex(z)) z<-format(z,digits=digits,trim=TRUE,scientific=NA)
    .pca_report_literal(z)
  }
  out<-c(sprintf("Showing %d of %d rows; %d columns. Long cells are marked as truncated.",nrow(d),n,p),"")
  # Repeat the first column and an explicit displayed row index in each block.
  blocks<-if(p<=5L) list(seq_len(p)) else lapply(split(seq.int(2L,p),ceiling(seq_len(p-1L)/4L)),function(i)c(1L,i))
  for(i in seq_along(blocks)) {
    a<-d[,blocks[[i]],drop=FALSE]; a<-cbind(data.frame(row_index=seq_len(nrow(a))),a)
    h<- .pca_report_literal(names(a)); z<-lapply(a,fmt)
    rows<-vapply(seq_len(nrow(a)),function(j)paste0("| ",paste(vapply(z,`[`,character(1),j),collapse=" | ")," |"),character(1))
    if(length(blocks)>1L) out<-c(out,paste0("Column block ",i," of ",length(blocks)),"")
    out<-c(out,paste0("| ",paste(h,collapse=" | ")," |"),paste0("| ",paste(rep("---",length(h)),collapse=" | ")," |"),rows,"")
  }
  out
}

#' Assemble a scientific report from a committed analysis
#' @param object A pca_fit or pca_explorer_result object from a trusted local analysis.
#' @param title Report title (plain text).
#' @param profile Scientific or teaching interpretation notes.
#' @param include_observations Include observation-level tables (identifiers and diagnostics). Default FALSE.
#' @return A pca_scientific_report object with full selected tables, analysis metadata and figure sources.
#' @details Does not refit PCA, clustering or bootstrap. Explorer stage failures are retained.
#'   No original source table is included in the rendered report. Figure labels can still reveal identifiers.
#'   The report object retains fit objects and is not an anonymized data product.
#' @examples
#' f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
#' a <- pca_report_data(f)
#' b <- pca_report_data(f, profile="teaching", include_observations=TRUE)
#' e <- pca_explorer_analyze(iris, list(variables=names(iris)[1:4]))
#' c <- pca_report_data(e, title="Iris analysis")
#' @export
pca_report_data <- function(object,title="Principal component analysis",profile=c("scientific","teaching"),include_observations=FALSE) {
  profile<-match.arg(profile); include_observations<-.pca_report_switch(include_observations,"include_observations")
  if(!is.character(title)||length(title)!=1L||is.na(title)||!nzchar(trimws(title))||nchar(title)>200L) .pca_stop("Supply a nonempty plain-text title of at most 200 characters.")
  explorer<-inherits(object,"pca_explorer_result"); f<-if(explorer) object$fit else object
  if(!inherits(f,"pca_fit")) .pca_stop("Expected a pca_fit or pca_explorer_result.")
  audit<-pca_object_audit(f); ex<-f$extra$experiment
  valid<-isTRUE(f$extra$variance_partition_valid)
  ev<-pca_table(f,"eigenvalues")
  if(!valid) {ev$explained_variance<-NA_real_;ev$cumulative_variance<-NA_real_;names(ev)[names(ev)=="eigenvalue"]<-"component_scale"}
  tables<-list(analysis=.pca_report_kv(list(method=f$method,engine=f$engine,active_rows=nrow(f$processed_data),variables=ncol(f$processed_data),retained_components=f$ncomp,centered=f$preprocessing$center,scaling=f$preprocessing$scale_method,variance_partition_valid=valid,creation_version=audit$creation_version,report_version=.pca_fit_version())),spectrum=ev)
  tables$object_audit<-.pca_report_kv(audit[c("status","issues","runtime_verified","legacy_inference_revalidated")])
  if(!is.null(ex)) tables$experimental_estimand<-.pca_report_kv(ex)
  if(!is.null(f$loadings)) tables$loadings<-pca_table(f,"loadings")
  if(is.data.frame(f$preprocessing$audit)) tables$preprocessing<-f$preprocessing$audit
  if(explorer) {
    tables$committed_settings<-.pca_report_kv(object$settings)
    tables$rng_kind<-.pca_report_kv(list(RNGkind=object$rng_kind))
    tables$analysis_stage_ledger<-object$ledger
    # Allowlist excludes source, individual scores and individual classifications by default.
    keep<-c("data_audit","design_summary","variable_axis","variable_joint","oc_axis","cluster_validation","bootstrap_ledger","alignment_ledger","bootstrap_axis","bootstrap_joint","bootstrap_oc","cluster_boot_ledger","jaccard","agreement")
    if(include_observations) keep<-c(keep,"scores","experimental_scores","clusters","membership","cluster_boot_reference")
    for(nm in intersect(keep,names(object$tables))) if(is.data.frame(object$tables[[nm]])) tables[[nm]]<-object$tables[[nm]]
    if(!is.null(object$aligned)) {
      tables$axis_stability<-object$aligned$axis_summary;tables$subspace_stability<-object$aligned$subspace_summary
    }
    if(!is.null(object$bootstrap_oc)) tables$bootstrap_oc_joint<-object$bootstrap_oc$variable
  } else {
    if(include_observations) tables$scores<-pca_table(f,"scores")
    logs<-list()
    stage<-function(name,fun) {
      w<-character(); a<-tryCatch(withCallingHandlers(fun(),warning=function(e){w<<-c(w,conditionMessage(e));invokeRestart("muffleWarning")}),error=identity)
      failed<-inherits(a,"error")
      logs[[length(logs)+1L]]<<-data.frame(stage=name,status=if(failed) "failed" else if(length(w)) "warning" else "ok",message=if(failed) conditionMessage(a) else "",warnings=paste(unique(w),collapse=" | "))
      if(failed) NULL else a
    }
    if(identical(f$method,"classical")) {
      m<-stage("descriptive variable metrics",function()pca_variable_metrics(f))
      if(!is.null(m)) {
        tables$variable_axis<-m$axis;tables$variable_joint<-m$variable
        if(isTRUE(m$geometry$correlation_pca)) {
          oc<-stage("descriptive Ovalles-Collins",function()pca_ovalles_collins(f))
          if(!is.null(oc)) tables$oc_axis<-oc$axis
        }
      }
    }
    if(length(logs)) tables$assembly_ledger<-do.call(rbind,logs)
    if(is.data.frame(f$inference$global)) tables$stored_inference_global<-f$inference$global
    if(is.data.frame(f$inference$axes)) tables$stored_inference_axes<-f$inference$axes
    if(is.data.frame(f$ncomp_selection$recommendations)) tables$stored_dimension_selection<-f$ncomp_selection$recommendations
    if(is.matrix(f$bootstrap$eigenvalue_ci)) tables$stored_legacy_bootstrap<-pca_table(f,"bootstrap_eigenvalues",bootstrap=f$bootstrap)
  }
  if(include_observations) tables$observation_diagnostics<-pca_diagnose(f)
  tables<-Filter(is.data.frame,tables)
  if(length(f$warnings)) tables$fit_warnings<-data.frame(warning=as.character(f$warnings))
  # Report counts independently of the displayed-row cap.
  ledgers<-grep("ledger$",names(tables),value=TRUE)
  counts<-lapply(ledgers,function(nm) {
    d<-tables[[nm]]
    if(!"status" %in% names(d)) return(NULL)
    tab<-table(d$status,useNA="ifany")
    data.frame(ledger=rep(nm,length(tab)),status=names(tab),count=as.integer(tab),row.names=NULL)
  })
  counts<-Filter(Negate(is.null),counts)
  if(length(counts)) tables<-c(list(stage_status_counts=do.call(rbind,counts)),tables)
  # Only atomic columns are printable. Fail explicitly rather than silently drop them.
  if(any(!vapply(tables,function(d)all(vapply(d,function(z)is.atomic(z)&&is.null(dim(z)),logical(1))),logical(1)))) .pca_stop("A selected report table contains a non-atomic column.")
  notes<-c(if(valid && all(is.finite(f$variance_explained))) paste0("Retained components account for ",format(sum(f$variance_explained),digits=6)," of the engine-defined variance/inertia partition (proportion).") else "An ordinary explained-variance interpretation is not established for this fit.",
    "Component signs are arbitrary. Near-tied axes may be unstable individually even when their subspace is stable.",
    "Cluster labels are descriptive, not tests of treatment effects. Diagnostic flags do not justify automatic deletion.",
    "Ovalles-Collins is a descriptive selection criterion, not a significance test. Bootstrap frequencies and percentile intervals are conditional on eligible attempts; coverage is not guaranteed.",
    "Experimental profiles and individual observations represent different estimands. Supplementary projections do not change the fitted PCA.",
    if(!include_observations) "Observation-level tables are omitted by default. Figures may still reveal identifiers or individual coordinates. Review before sharing.",
    if(profile=="teaching") "Exercise: compare scaling, the retained variance and variable contributions. Explain why a high bootstrap selection frequency is not a p-value.")
  if(!is.null(tables$assembly_ledger) && any(tables$assembly_ledger$status!="ok")) notes<-c(notes,"Some descriptive tables could not be assembled. Inspect the assembly ledger.")
  if(explorer && any(object$ledger$status!="ok")) notes<-c(notes,"Some analysis stages reported warnings or failures. Inspect the stage ledger before interpretation.")
  if(!explorer) notes<-c(notes,"Standalone fit: original analysis session and optional Explorer results were not supplied. Stored legacy inference, if present, is not revalidated. Session below describes report assembly only.")
  sources<-if(explorer) object[c("cluster","bootstrap_metrics","bootstrap_oc","cluster_bootstrap")] else list()
  structure(list(title=title,profile=profile,tables=tables,notes=notes,fit=f,sources=sources,
    cutoff=if(explorer) object$settings$cutoff else .5,session=if(explorer) utils::capture.output(object$session) else utils::capture.output(utils::sessionInfo()),
    include_observations=include_observations,session_role=if(explorer) "analysis" else "assembly"),class="pca_scientific_report")
}

.pca_report_markdown <- function(report,figures,ledger,max_rows,digits) {
  txt<-c(paste0("# ",.pca_report_literal(report$title,200L)),"",paste0("Profile: ",report$profile),"","## Interpretation and scope","",paste0("- ",.pca_report_literal(report$notes,1000L)),"")
  for(nm in names(report$tables)) txt<-c(txt,paste0("## ",.pca_report_literal(gsub("_"," ",nm,fixed=TRUE))),"",.pca_report_table_md(report$tables[[nm]],max_rows,digits))
  if(nrow(ledger)) txt<-c(txt,"## Figure generation ledger","",.pca_report_table_md(ledger,max_rows,digits))
  if(length(figures)) {
    txt<-c(txt,"## Scientific figures","")
    for(nm in names(figures)) txt<-c(txt,paste0("![",.pca_report_literal(nm),"](",figures[[nm]],"){width=85%}"),"",paste0("Figure: ",.pca_report_literal(nm)),"")
  }
  c(txt,paste0("## Session information (",report$session_role,")"),"",paste0("- ",.pca_report_literal(report$session,500L)),"", "## Reproduction", "", "Use the original trusted data and committed settings, recorded RNG kind and seed, and matching package versions. No data are refitted by this renderer. The full selected tables are available in the report object; displayed tables may be truncated.","")
}

#' Render a snapshot-based scientific report
#' @param report A pca_scientific_report from pca_report_data.
#' @param file New output path ending in html, docx, pdf or md. Existing files are rejected.
#' @param figures Generate scientific figures from existing estimates (not available for md).
#' @param interactive Embed a self-contained Plotly score widget in HTML only. Requires three informative components.
#' @param max_rows Maximum displayed rows per table (1-1000). Full tables remain in report.
#' @param digits Display precision (2-12 significant digits).
#' @param style Figure editorial settings.
#' @param pdf_engine Installed LaTeX engine: xelatex or pdflatex.
#' @return Invisible list with output path, size, MD5, figure ledger and report format.
#' @details HTML and Word require Pandoc via rmarkdown; PDF additionally requires LaTeX.
#'   Interactive HTML requires htmlwidgets, Plotly and base64enc. Use only trusted local results.
#'   Figure failures are recorded and do not abort textual reporting. Markdown is text-only.
#'   Word tables are editable; figures are embedded images. No concurrent writers are supported.
#' @examples
#' f <- pca_fit(iris[,1:4], ncomp=2)
#' a <- pca_report_data(f)
#' pca_report_render(a, tempfile(fileext=".md"), figures=FALSE)
#' if (requireNamespace("rmarkdown", quietly=TRUE) && rmarkdown::pandoc_available()) {
#'   pca_report_render(a, tempfile(fileext=".html"), figures=FALSE)
#'   pca_report_render(a, tempfile(fileext=".docx"), figures=FALSE)
#' }
#' @export
pca_report_render <- function(report,file,figures=TRUE,interactive=FALSE,max_rows=20L,digits=5L,style=pca_plot_style(),pdf_engine=c("xelatex","pdflatex")) {
  if(!inherits(report,"pca_scientific_report")) .pca_stop("Use pca_report_data first.")
  figures<-.pca_report_switch(figures,"figures"); interactive<-.pca_report_switch(interactive,"interactive")
  max_rows<-.pca_report_int(max_rows,"max_rows",1,1000);digits<-.pca_report_int(digits,"digits",2,12)
  style<-.pca_check_plot_style(style);pdf_engine<-match.arg(pdf_engine)
  if(!is.character(file)||length(file)!=1L||is.na(file)||!nzchar(file)||!dir.exists(dirname(file))) .pca_stop("Supply a new file in an existing directory.")
  ext<-tolower(tools::file_ext(file));if(!ext %in% c("md","html","docx","pdf")) .pca_stop("Unsupported report extension.")
  if((ext=="md"&&figures)||(ext!="html"&&interactive)) .pca_stop("Markdown is text-only; interactive output is HTML-only.")
  file<-file.path(normalizePath(dirname(file),winslash="/",mustWork=TRUE),basename(file))
  exists<-function(x) {l<-Sys.readlink(x);file.exists(x)||(!is.na(l)&&nzchar(l))}
  if(exists(file)) .pca_stop("Destination already exists.")
  if(ext!="md") {
    .pca_require("rmarkdown","report rendering")
    if(!rmarkdown::pandoc_available()) .pca_stop("Pandoc is required.")
  }
  if(ext=="pdf"&&!nzchar(Sys.which(pdf_engine))) .pca_stop("Install the selected LaTeX engine and make it available on PATH.")
  if(interactive) .pca_require("base64enc","embedded interactive report")
  dir<-tempfile("pcalab-report-",tmpdir=dirname(file));if(!dir.create(dir)) .pca_stop("Cannot create staging directory.")
  on.exit(unlink(dir,recursive=TRUE),add=TRUE)
  f<-report$fit;s<-report$sources;ledger<-data.frame(figure=character(),status=character(),message=character(),warnings=character()); files<-list();widget<-NULL
  attempt<-function(name,fun,html=FALSE) {
    w<-character(); suffix<-if(html) "html" else if(ext=="pdf") "pdf" else "png"
    fn<-paste0("figure-",nrow(ledger)+1L,".",suffix);path<-file.path(dir,fn)
    a<-tryCatch(withCallingHandlers({p<-fun();pca_export_figure(p,path,style);TRUE},warning=function(e){w<<-c(w,conditionMessage(e));invokeRestart("muffleWarning")}),error=identity)
    ok<-isTRUE(a);ledger<<-rbind(ledger,data.frame(figure=name,status=if(ok) "ok" else "failed",message=if(ok) "" else conditionMessage(a),warnings=paste(unique(w),collapse=" | ")))
    if(ok) {if(html) widget<<-path else files[[name]]<<-fn}
  }
  if(figures) {
    if(isTRUE(f$extra$variance_partition_valid)) attempt("Component spectrum",function()pca_plot(f,"scree",style=style))
    if(f$ncomp>=2L) attempt("Component scores",function()if(!is.null(f$extra$experiment)) pca_plot_experiment(f,view="combined",style=style) else pca_plot(f,"scores",style=style))
    if(identical(f$method,"classical")) attempt("Variable contributions",function()pca_plot_variable(if(is.null(s$bootstrap_metrics))f else s$bootstrap_metrics,metric="contribution_pct",components=1L,style=style))
    if(!is.null(s$cluster)) attempt("Clustering",function()pca_plot_cluster(s$cluster,"scores",style=style))
    if(!is.null(s$cluster_bootstrap)) attempt("Consensus",function()pca_plot_cluster(s$cluster_bootstrap,"consensus",style=style))
    if(!is.null(report$tables$oc_axis)) attempt("OC selection threshold",function()pca_plot_oc(if(is.null(s$bootstrap_oc)) f else s$bootstrap_oc,"threshold",cutoff=report$cutoff,style=style))
    if(!is.null(s$bootstrap_oc)) attempt("OC selection frequency",function()pca_plot_oc(s$bootstrap_oc,"frequency",cutoff=report$cutoff,style=style))
  }
  if(interactive) attempt("Interactive score geometry",function()pca_plot_3d(f,style=style),TRUE)
  md<-file.path(dir,"report.md");writeLines(.pca_report_markdown(report,files,ledger,max_rows,digits),md,useBytes=TRUE)
  target<-file.path(dir,paste0("output.",ext))
  if(ext=="md") {if(!file.copy(md,target)) .pca_stop("Cannot stage Markdown.")} else {
    options<-c("--standalone",paste0("--resource-path=",shQuote(normalizePath(dir,winslash="/"))))
    if(ext=="html") options<-c(options,"--toc","--metadata=pagetitle:pcaLab-report","--self-contained")
    if(ext=="pdf") options<-c(options,paste0("--pdf-engine=",pdf_engine),"-V","geometry:margin=23mm")
    rmarkdown::pandoc_convert(md,to=switch(ext,html="html5",docx="docx",pdf="latex"),from="markdown-raw_html-raw_tex-tex_math_dollars-implicit_figures",output=target,options=options,verbose=FALSE)
    if(!is.null(widget)) {
      # Isolate the trusted local widget in a sandboxed data-URI iframe.
      if(file.info(widget)$size>50*1024^2) .pca_stop("Interactive widget exceeds the 50 MiB embedding guard.")
      encoded<-base64enc::base64encode(widget)
      html<-paste(readLines(target,warn=FALSE,encoding="UTF-8"),collapse="\n")
      if(!grepl("</body>",html,fixed=TRUE)) .pca_stop("Cannot locate HTML body for interactive embedding.")
      frame<-paste0('<section><h2>Interactive score geometry</h2><iframe title="Interactive PCA scores" sandbox="allow-scripts" style="width:100%;height:650px;border:0" src="data:text/html;base64,',encoded,'"></iframe></section>\n</body>')
      writeLines(sub("</body>",frame,html,fixed=TRUE),target,useBytes=TRUE)
    }
  }
  if(!file.exists(target)||file.info(target)$size<=0) .pca_stop("Report conversion produced no output.")
  if(ext %in% c("html","pdf")&&!isTRUE(pca_graphic_audit(target)$signature_ok)) .pca_stop("Report signature check failed.")
  if(ext=="docx") {
    entries<-utils::unzip(target,list=TRUE)$Name
    if(!all(c("[Content_Types].xml","word/document.xml") %in% entries)) .pca_stop("Invalid DOCX archive.")
  }
  if(exists(file)||!file.rename(target,file)) .pca_stop("Could not publish report without overwriting.")
  invisible(list(file=file,format=ext,bytes=file.info(file)$size,md5=unname(tools::md5sum(file)),figure_ledger=ledger,interactive_embedded=!is.null(widget),max_rows=max_rows,digits=digits,version=.pca_fit_version()))
}
