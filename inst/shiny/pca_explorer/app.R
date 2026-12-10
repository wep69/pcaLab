# Local Explorer. No package installation, external API calls or uploaded code.
ui <- shiny::fluidPage(
  shiny::tags$head(shiny::tags$style(shiny::HTML("body{color:#172b40} .well{background:#f5f7fa} .explorer-note{border-left:4px solid #0072B2;padding:10px;background:#f4f8fb;margin:10px 0} .shiny-output-error{white-space:pre-wrap} .table{font-size:13px}"))),
  shiny::titlePanel("pcaLab Explorer | Research workflow"),
  shiny::p(class="explorer-note","Local analysis. Select responses and experimental roles explicitly. All results use the last successful committed configuration. Bootstrap frequencies are descriptive, not p-values."),
  shiny::sidebarLayout(
    shiny::sidebarPanel(width=4,
      shiny::h4("1. Data"),
      shiny::selectInput("source","Source",c("Iris demonstration"="iris","Balanced block demonstration"="blocks","Upload CSV"="csv")),
      shiny::conditionalPanel("input.source == 'csv'",
        shiny::fileInput("file","CSV (maximum 4 MiB)",accept=c(".csv",".txt")),
        shiny::selectInput("delimiter","Delimiter",c("Comma"=",","Semicolon"=";","Tab"="\t")),
        shiny::selectInput("decimal","Decimal mark",c("Period"=".","Comma"=","))),
      shiny::selectInput("variables","Numeric response columns",choices=NULL,multiple=TRUE),
      shiny::selectInput("id","Observation identifier (optional)",choices=c("Generated"="")),
      shiny::h4("2. Design and PCA"),
      shiny::selectInput("design","Design",c("No design"="none","CRD","RCBD","factorial","split_plot","repeated")),
      shiny::conditionalPanel("input.design != 'none'",
        shiny::selectInput("treatment","Treatment factors",choices=NULL,multiple=TRUE),
        shiny::selectInput("block","Block",choices=c("None"="")),
        shiny::selectInput("unit","Experimental unit (globally unique)",choices=c("None"="")),
        shiny::selectInput("time","Numeric time",choices=c("None"="")),
        shiny::conditionalPanel("input.design == 'split_plot'",shiny::selectInput("whole_plot","Whole plot",choices=c("None"="")),shiny::selectInput("whole_plot_factors","Whole-plot treatment factors",choices=NULL,multiple=TRUE)),
        shiny::selectInput("within","Within-unit treatment factors",choices=NULL,multiple=TRUE),
        shiny::selectInput("level","PCA level",c("Individual"="individual","Arithmetic means"="means","Weighted means"="weighted_means","Adjusted means (limited fixed model)"="adjusted_means")),
        shiny::conditionalPanel("input.level == 'weighted_means'",shiny::selectInput("weight","Weight column",choices=c("None"=""))),
        shiny::conditionalPanel("input.level == 'means' || input.level == 'weighted_means'",shiny::selectInput("unit_policy","Unit weighting",c("Require explicit policy"="error","Equal units"="equal_units","Equal rows"="equal_rows")))),
      shiny::selectInput("method","PCA engine",c("classical","nipals","randomized","incremental","robust")),
      shiny::checkboxInput("scale","Standardize responses",TRUE),
      shiny::selectInput("transform","Transformation",c("none","log1p","sqrt")),
      shiny::numericInput("ncomp","Retained components",2,min=1,max=100,step=1),
      shiny::numericInput("seed","Random seed",123,min=0,max=2147483647,step=1),
      shiny::h4("3. Clustering"),
      shiny::selectInput("cluster","Method",c("none","hclust","kmeans","pam","clara","dbscan","hdbscan","mclust","fuzzy")),
      shiny::conditionalPanel("input.cluster != 'none'",shiny::numericInput("cluster_dims","Number of leading PC axes for clustering",2,min=1,max=100),
        shiny::conditionalPanel("input.cluster != 'dbscan' && input.cluster != 'hdbscan'",shiny::numericInput("k","Number of clusters",3,min=2,max=100)),
        shiny::conditionalPanel("input.cluster == 'hclust'",shiny::selectInput("linkage","Linkage",c("ward.D2","average","complete","single","mcquitty"))),
        shiny::conditionalPanel("input.cluster == 'dbscan' || input.cluster == 'hdbscan'",shiny::numericInput("minPts","minPts",5,min=2,max=5000)),
        shiny::conditionalPanel("input.cluster == 'dbscan'",shiny::numericInput("eps","DBSCAN epsilon",.5,min=.0001))),
      shiny::h4("4. Variable selection and bootstrap"),
      shiny::sliderInput("cutoff","Ovalles-Collins cutoff",.5,.7,.5,step=.01),
      shiny::checkboxInput("bootstrap","Run design-aware bootstrap",FALSE),
      shiny::conditionalPanel("input.bootstrap",shiny::selectInput("scheme","Sampling scheme",c("iid","stratified","unit","block","whole_plot")),
        shiny::checkboxInput("confirm","I have reviewed sampling-unit exchangeability and target population",FALSE),
        shiny::numericInput("nboot","Attempts",200,min=2,max=2000),
        shiny::numericInput("workers","PSOCK workers",1,min=1,max=8),
        shiny::numericInput("batch_size","Batch size",32,min=1,max=256),
        shiny::numericInput("min_valid","Minimum eligible attempts",100,min=2,max=2000),
        shiny::sliderInput("min_fraction","Minimum eligible fraction",.1,1,.8,step=.05),
        shiny::sliderInput("conf","Nominal pointwise interval level",.8,.99,.95,step=.01),
        shiny::checkboxInput("cluster_bootstrap","Re-estimate clustering in bootstrap",FALSE)),
      shiny::actionButton("run","Run / commit analysis",class="btn-primary"),
      shiny::p("A long bootstrap blocks this session until completion. Start with a small diagnostic run.")),
    shiny::mainPanel(width=8,
      shiny::textOutput("status"),shiny::textOutput("snapshot"),
      shiny::tabsetPanel(
        shiny::tabPanel("Data",shiny::textOutput("data_info"),shiny::tableOutput("preview")),
        shiny::tabPanel("Results",shiny::selectInput("table","Table",choices=NULL),shiny::tableOutput("result_table"),shiny::downloadButton("download_table","Download full CSV"),shiny::p("CSV may contain original labels. Import identifiers as text and do not execute spreadsheet formulas from untrusted labels.")),
        shiny::tabPanel("Scientific figures",shiny::selectInput("figure","Figure",c("Scree"="scree","Scores"="scores","Experimental scores"="experiment","Contribution"="contribution","Communality"="communality","OC threshold"="oc","OC frequency"="frequency","Cluster scores"="clusters","Dendrogram"="dendrogram","Silhouette"="silhouette","Consensus"="consensus","Jaccard"="jaccard")),
          shiny::numericInput("axis1","Horizontal component",1,min=1,max=100),shiny::numericInput("axis2","Vertical component",2,min=1,max=100),
          shiny::selectInput("preset","Editorial preset",c("double_column","single_column","presentation")),shiny::selectInput("palette","Palette",c("accessible","grayscale")),
          shiny::plotOutput("figure_plot",height="500px"),shiny::selectInput("format","Export format",c("pdf","svg","png","tiff")),shiny::downloadButton("download_figure","Export current figure")),
        shiny::tabPanel("Interactive 3D",shiny::selectInput("figure3d","Family",c("scores","experimental","biplot","clusters","trajectory","loadings")),
          shiny::numericInput("axis3","Third component (first two from Scientific figures)",3,min=1,max=100),
          shiny::sliderInput("alpha","Transparency",.1,1,.8,step=.1),
          if(requireNamespace("plotly",quietly=TRUE)) plotly::plotlyOutput("interactive",height="600px") else shiny::p("Install optional package plotly for this tab."),
          shiny::downloadButton("download_html","Export self-contained HTML (requires Pandoc)")),
        shiny::tabPanel("Scientific report",shiny::selectInput("report_format","Report format",c("html","docx","pdf","md")),
          shiny::selectInput("report_profile","Report profile",c("scientific","teaching")),shiny::checkboxInput("report_figures","Include figures",TRUE),
          shiny::checkboxInput("report_interactive","Embed interactive scores in HTML",FALSE),shiny::checkboxInput("report_observations","Include observation-level tables",FALSE),
          shiny::numericInput("report_rows","Maximum rows per table",20,min=1,max=1000),
          shiny::downloadButton("download_report","Export committed report"),shiny::p("Reports use the committed analysis. Review figures and identifiers before sharing. PDF needs LaTeX; HTML and Word need Pandoc.")),
        shiny::tabPanel("Reproducibility",shiny::verbatimTextOutput("settings"),shiny::tableOutput("ledger"),shiny::downloadButton("download_inputs","Inputs and settings (RDS)"),shiny::downloadButton("download_script","Reproduction script (.R)"),shiny::downloadButton("download_session","Session information"),shiny::p("Keep the RDS and script together. Read only your own trusted exported RDS. The file contains original data; store securely."))))))

server <- function(input,output,session) {
  committed<-shiny::reactiveVal(NULL); status<-shiny::reactiveVal("Select data and click Run / commit analysis.")
  source_data<-shiny::reactive({
    shiny::req(input$source)
    if(input$source=="iris") return(datasets::iris)
    if(input$source=="blocks") {
      d<-expand.grid(trt=LETTERS[1:5],block=1:5,KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE)
      d$id<-sprintf("plot%02d",seq_len(nrow(d))); t<-match(d$trt,LETTERS); b<-d$block
      d$yield<-20+2*t+.4*b+sin(t*b); d$height<-30+sin(t)*3+.7*b+cos(t*b)
      d$N<-2+.1*t+.1*cos(t*b); d$P<-.4+.02*t^2+.03*sin(t*b)
      return(d)
    }
    shiny::req(input$file)
    shiny::validate(shiny::need(input$file$size<=4*1024^2,"Upload must be at most 4 MiB."),shiny::need(input$delimiter!=input$decimal,"Delimiter and decimal mark must differ."))
    d<-utils::read.table(input$file$datapath,header=TRUE,sep=input$delimiter,dec=input$decimal,quote='"',comment.char="",check.names=FALSE,colClasses="character",na.strings="",row.names=NULL,fill=FALSE,nrows=5001L,encoding="UTF-8")
    shiny::validate(shiny::need(nrow(d)>=2L&&nrow(d)<=5000L&&ncol(d)<=200L&&!anyDuplicated(names(d))&&all(nzchar(names(d))),"CSV must have 2-5000 rows and <=200 uniquely named columns."))
    d
  })
  shiny::observeEvent(list(input$source,input$file,input$delimiter,input$decimal),{
    committed(NULL); status("Source changed. Run an analysis.")
    d<-tryCatch(source_data(),error=identity)
    if(inherits(d,"error")) {status(paste("Data not ready:",conditionMessage(d)));return(invisible(NULL))}
    nm<-names(d); status("New data loaded. Run an analysis.")
    sel<-if(input$source=="iris") names(d)[1:4] else if(input$source=="blocks") c("yield","height","N","P") else character()
    shiny::updateSelectInput(session,"variables",choices=nm,selected=sel)
    for(id in c("id","block","unit","time","whole_plot","weight")) shiny::updateSelectInput(session,id,choices=c("None / generated"="",stats::setNames(nm,nm)),selected=if(id=="id"&&"observation_id" %in% nm) "observation_id" else if(input$source=="blocks"&&id=="id") "id" else if(input$source=="blocks"&&id=="block") "block" else "")
    for(id in c("treatment","within","whole_plot_factors")) shiny::updateSelectInput(session,id,choices=nm,selected=if(id=="treatment"&&input$source=="iris") "Species" else if(id=="treatment"&&input$source=="blocks") "trt" else character())
  },ignoreNULL=FALSE,priority=100)
  draft<-shiny::reactive({
    s<-.pca_explorer_defaults(); for(nm in names(s)) {z<-input[[nm]]; if(!is.null(z)) s[nm]<-list(z) else if(nm %in% c("variables","treatment","within","whole_plot_factors")) s[nm]<-list(character())}
    if(s$design=="none") {s$level<-"individual";s$unit_policy<-"error"}
    if(s$design!="split_plot") {s$whole_plot<-"";s$whole_plot_factors<-character()}
    if(s$level %in% c("individual","adjusted_means")) s$unit_policy<-"error"
    if(!s$bootstrap) s$cluster_bootstrap<-FALSE
    .pca_explorer_settings(s)
  })
  shiny::observeEvent(input$run,{
    committed(NULL); status("Running analysis.")
    a<-tryCatch(shiny::withProgress(message="Running pcaLab",value=.2,{
      d<-source_data();s<-draft()
      # Decimal normalization applies only to explicitly numeric roles, never identifiers.
      if(input$source=="csv"&&input$decimal==",") for(nm in unique(c(s$variables,if(s$design!="none"&&nzchar(s$time)) s$time,if(s$level=="weighted_means") s$weight))) if(nm %in% names(d)) d[[nm]]<-sub(",",".",d[[nm]],fixed=TRUE)
      pca_explorer_analyze(d,s)
    }),error=identity)
    if(inherits(a,"error")) {status(paste("Analysis failed:",conditionMessage(a)));return(invisible(NULL))}
    committed(a); shiny::updateSelectInput(session,"table",choices=names(a$tables),selected="scores")
    status(sprintf("Committed %s PCA; %d components. %d stage(s) with warnings or failures; inspect ledger.",a$settings$method,a$fit$ncomp,sum(a$ledger$status!="ok")))
  })
  a<-shiny::reactive({z<-committed();shiny::validate(shiny::need(!is.null(z),"Run a successful analysis first."));z})
  output$status<-shiny::renderText(status())
  output$snapshot<-shiny::renderText({z<-committed();if(is.null(z)) return("");s<-tryCatch(draft(),error=function(e) NULL);if(!identical(s,z$settings)) "Draft settings differ from committed results. Run again to apply them." else "Results match committed analysis settings."})
  output$data_info<-shiny::renderText({d<-source_data();sprintf("%d observations, %d columns; preview of first 20 rows.",nrow(d),ncol(d))})
  output$preview<-shiny::renderTable(utils::head(source_data(),20),rownames=FALSE)
  tab<-shiny::reactive({z<-a();shiny::req(input$table);shiny::validate(shiny::need(input$table %in% names(z$tables),"Choose a result table."));z$tables[[input$table]]})
  output$result_table<-shiny::renderTable(utils::head(tab(),100),rownames=FALSE)
  output$ledger<-shiny::renderTable(a()$ledger)
  output$settings<-shiny::renderPrint(dput(a()$settings))
  sty<-shiny::reactive(pca_plot_style(input$preset,palette=input$palette))
  dims<-shiny::reactive(c(as.integer(input$axis1),as.integer(input$axis2)))
  require_object<-function(x,label) {shiny::validate(shiny::need(!is.null(x),paste(label,"not available; check configuration and stage ledger.")));x}
  plot2<-shiny::reactive({z<-a();s<-sty();d<-dims();f<-z$fit;bm<-z$bootstrap_metrics;bo<-z$bootstrap_oc;cl<-z$cluster;bc<-z$cluster_bootstrap
    switch(input$figure,
      scree=pca_plot(f,"scree",style=s),scores=pca_plot(f,"scores",dims=d,style=s),
      experiment=pca_plot_experiment(f,view="combined",dims=d,style=s),
      contribution=pca_plot_variable(if(is.null(bm)) f else bm,components=d[1],style=s),
      communality=pca_plot_variable(if(is.null(bm)) f else bm,scope="subspace",metric="communality",components=d[1],style=s),
      oc=pca_plot_oc(if(is.null(bo)) f else bo,cutoff=z$settings$cutoff,components=d[1],style=s),
      frequency=pca_plot_oc(require_object(bo,"OC bootstrap"),"frequency",cutoff=z$settings$cutoff,style=s),
      clusters=pca_plot_cluster(require_object(cl,"Clustering"),dims=d,style=s),
      dendrogram=pca_plot_cluster(require_object(cl,"Clustering"),"dendrogram",style=s),
      silhouette=pca_plot_cluster(require_object(cl,"Clustering"),"silhouette",style=s),
      consensus=pca_plot_cluster(require_object(bc,"Cluster bootstrap"),"consensus",style=s),
      jaccard=pca_plot_cluster(require_object(bc,"Cluster bootstrap"),"jaccard",style=s))
  })
  output$figure_plot<-shiny::renderPlot(print(plot2()))
  plot3<-shiny::reactive({z<-a();pca_plot_3d(if(input$figure3d=="clusters") require_object(z$cluster,"Clustering") else z$fit,type=input$figure3d,dims=c(dims(),as.integer(input$axis3)),style=sty(),alpha=input$alpha)})
  if(requireNamespace("plotly",quietly=TRUE)) output$interactive<-plotly::renderPlotly(plot3())
  output$download_table<-shiny::downloadHandler(filename=function() paste0(input$table,".csv"),content=function(file) utils::write.csv(tab(),file,row.names=FALSE,na=""))
  output$download_inputs<-shiny::downloadHandler(filename="pcalab_inputs.rds",content=function(file) {z<-a();saveRDS(list(data=z$source,settings=z$settings,version=z$version,rng_kind=z$rng_kind),file)})
  output$download_script<-shiny::downloadHandler(filename="reproduce.R",content=function(file) {a();writeLines(c('library(pcaLab)','x <- readRDS("pcalab_inputs.rds")','if (as.character(packageVersion("pcaLab")) != x$version) warning("Package version differs")','do.call(RNGkind, as.list(x$rng_kind))','result <- pca_explorer_analyze(x$data, x$settings)','print(result$ledger)','sessionInfo()'),file)})
  output$download_session<-shiny::downloadHandler(filename="sessionInfo.txt",content=function(file) writeLines(utils::capture.output(a()$session),file))
  export<-function(p,file,ext) {tmp<-tempfile(fileext=paste0(".",ext));on.exit(unlink(tmp),add=TRUE);pca_export_figure(p,tmp,style=sty());if(!file.copy(tmp,file,overwrite=TRUE)) stop("Download copy failed.")}
  output$download_figure<-shiny::downloadHandler(filename=function() paste0("pcalab_",input$figure,".",input$format),content=function(file) export(plot2(),file,input$format))
  output$download_report<-shiny::downloadHandler(filename=function() paste0("pcalab_report.",input$report_format),content=function(file) {
    z<-a(); ext<-input$report_format;tmp<-tempfile(fileext=paste0(".",ext));on.exit(unlink(tmp),add=TRUE)
    report<-pca_report_data(z,profile=input$report_profile,include_observations=isTRUE(input$report_observations))
    pca_report_render(report,tmp,figures=ext!="md"&&isTRUE(input$report_figures),interactive=ext=="html"&&isTRUE(input$report_interactive),max_rows=input$report_rows,style=sty())
    if(!file.copy(tmp,file,overwrite=TRUE)) stop("Report download copy failed.")
  })
  output$download_html<-shiny::downloadHandler(filename="pcalab_3d.html",content=function(file) export(plot3(),file,"html"))
}
shiny::shinyApp(ui,server)
