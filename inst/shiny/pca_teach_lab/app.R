# Advanced local teaching lab; the scientific Explorer is a separate application.
ui <- shiny::fluidPage(
  shiny::titlePanel("pcaLab | Advanced teaching laboratory"),
  shiny::withMathJax(),
  shiny::p("Constructed agronomy data: five treatments in five complete blocks, four traits. No field evidence or treatment significance tests."),
  shiny::sidebarLayout(
    shiny::sidebarPanel(
      shiny::selectInput("scenario","Teaching scenario",c("Balanced blocks"="balanced","Change yield to kg/ha"="mixed_units","Injected extreme yield (retained)"="outlier")),
      shiny::checkboxInput("standardize","Unit variance scaling",TRUE),
      shiny::selectInput("level","Active PCA geometry",c("Individual plots"="individual","Treatment means"="means")),
      shiny::sliderInput("angle","Projection angle (degrees)",0,180,45,step=1),
      shiny::sliderInput("rank","Reconstruction rank",1,4,2,step=1),
      shiny::sliderInput("k","Ward groups (PC1 and PC2)",2,4,3,step=1),
      shiny::sliderInput("cutoff","Ovalles-Collins cutoff",.50,.70,.50,step=.01),
      shiny::helpText("Change one setting at a time; compare the geometry before interpreting the result."),
      shiny::tags$hr(),
      shiny::numericInput("nboot","Teaching bootstrap attempts",50,min=10,max=200,step=10),
      shiny::numericInput("seed","Bootstrap seed",123,min=0,max=2147483647,step=1),
      shiny::actionButton("run_boot","Run whole-block bootstrap"),
      shiny::helpText("Assumes exchangeable blocks for illustration. Not calibrated inference; small numbers of attempts are for teaching."),
      shiny::downloadButton("worksheet","Download current calculation (R script)")
    ),
    shiny::mainPanel(shiny::tabsetPanel(
      shiny::tabPanel("1. Projection",shiny::p("The first two processed traits define a separate planar illustration, not necessarily the first two PCs of the four-trait fit."),
        shiny::tags$p("\\(t=Zv,\\;\\operatorname{Var}(t)=v^TSv,\\;\\lVert v\\rVert_2=1\\)."),
        shiny::plotOutput("projection"),shiny::plotOutput("variance_curve"),shiny::verbatimTextOutput("projection_text")),
      shiny::tabPanel("2. Eigen and SVD",shiny::tags$p("\\(SV=V\\Lambda,\\; Z=UDV^T,\\;\\lambda_j=d_j^2/(n-1)\\)."),
        shiny::p("The sign of a unit eigenvector is arbitrary; simultaneous reversal of the score column preserves the reconstruction."),
        shiny::tableOutput("spectrum"),shiny::tableOutput("covariance"),shiny::tableOutput("eigenvectors"),shiny::verbatimTextOutput("algebra"),
        shiny::h4("Near-tied eigenvalues"),shiny::p("Constructed 3D covariance: the first two directions can rotate while their joint plane stays unchanged under this in-plane perturbation."),
        shiny::sliderInput("gap","Initial gap between first two eigenvalues",.001,.5,.02,step=.001),
        shiny::sliderInput("perturb","Off-diagonal perturbation",0,.2,.05,step=.01),
        shiny::verbatimTextOutput("tie_demo")),
      shiny::tabPanel("3. Scaling and rank",shiny::p("Compare the explained fractions on individual plots under covariance and correlation PCA. Reconstruction below uses the active level and its processed units; RMSE across differently scaled fits is not directly comparable."),
        shiny::plotOutput("scaling_plot"),shiny::tags$p("\\(\\widehat Z_k=T_kV_k^T\\)."),shiny::plotOutput("reconstruction"),shiny::tableOutput("errors"),shiny::tableOutput("residuals")),
      shiny::tabPanel("4. Experimental PCA",shiny::p("Compare separate fits, not matched axes. Supplementary points do not change the active fit. Group colors do not establish significant treatment differences."),
        shiny::plotOutput("individual_plot"),shiny::plotOutput("means_plot"),shiny::tableOutput("source_table")),
      shiny::tabPanel("5. Clustering",shiny::p("Ward clustering in the first two score directions. Changing the active geometry or k changes the descriptive partition. An extreme observation is not automatically an error."),
        shiny::plotOutput("cluster_scores"),shiny::plotOutput("dendrogram"),shiny::tableOutput("cluster_table")),
      shiny::tabPanel("6. Variable selection",shiny::p("Ovalles-Collins uses correlation PCA: select when the absolute eigenvector coefficient strictly exceeds the component-specific threshold. This is not a significance test."),
        shiny::tags$p("\\(SC_h=c/\\sqrt{\\lambda_h}\\)."),shiny::plotOutput("oc_plot"),shiny::tableOutput("oc_table")),
      shiny::tabPanel("7. Bootstrap",shiny::textOutput("boot_status"),shiny::p("The displayed bootstrap is a committed snapshot. Change settings and rerun if necessary. Conditional selection frequencies are not p-values. Axes with insufficient eligible draws have missing intervals."),
        shiny::tableOutput("boot_ledger"),shiny::plotOutput("boot_contribution"),shiny::tableOutput("boot_frequency")),
      shiny::tabPanel("8. Interactive 3D",shiny::p("Rotate and inspect three positive retained axes. This is not a substitute for static figures or a significance test."),
        if(requireNamespace("plotly",quietly=TRUE)) plotly::plotlyOutput("plot3d",height="550px") else shiny::p("Install plotly to use this optional view.")),
      shiny::tabPanel("9. Exercises",shiny::p("Predict first, check your answer, then verify the result by changing the controls."),
        shiny::radioButtons("q1","1. Convert yield from t/ha to kg/ha under correlation PCA. What changes?",c("Standardized geometry stays the same, up to eigenvector signs"="a","All eigenvalues increase 1000-fold"="b","The number of observations increases"="c"),selected=character(0)),
        shiny::radioButtons("q2","2. What happens to reconstruction RMSE when the retained rank increases within one fit?",c("It must increase"="a","It cannot increase"="b","It is unrelated to rank"="c"),selected=character(0)),
        shiny::radioButtons("q3","3. Does OC selection establish a significant treatment effect?",c("Yes"="a","Only at cutoff 0.70"="b","No, it is a descriptive variable-component criterion"="c"),selected=character(0)),
        shiny::radioButtons("q4","4. What is the resampling unit in this bootstrap?",c("A whole block"="a","A cell of the data matrix"="b","A principal component"="c"),selected=character(0)),
        shiny::radioButtons("q5","5. If two eigenvalues are nearly tied, what can be stable?",c("The sign of each eigenvector is fixed"="a","The joint subspace even if individual axes are unstable"="b","Every individual axis must be stable"="c"),selected=character(0)),
        shiny::actionButton("check","Check answers"),shiny::verbatimTextOutput("feedback"),
        shiny::h4("Practical assignments"),shiny::tags$ol(
          shiny::tags$li("Set angle to 0, 90 and the maximum of the variance curve. Compare projected variance with the leading eigenvalue of the two-trait covariance."),
          shiny::tags$li("Compare the mixed-units scenario with and without scaling. Explain why the covariance geometry changes."),
          shiny::tags$li("Compare individual and mean PCA. Identify active versus supplementary rows, and explain why axes need not correspond."),
          shiny::tags$li("Inject the extreme observation. Compare scores, Ward groups and reconstruction residuals without deleting it."),
          shiny::tags$li("Compare cutoffs 0.50 and 0.70, then run the bootstrap with 50 and 200 attempts. Report denominators, unstable axes and limitations.")))
    ))
  )
)

server <- function(input,output,session) {
  settings<-shiny::reactive({
    shiny::req(input$scenario,!is.null(input$standardize),input$level,!is.null(input$angle),input$rank,input$cutoff,input$k)
    list(scenario=input$scenario,standardize=input$standardize,angle=input$angle,
      rank=input$rank,cutoff=input$cutoff,k=input$k,level=input$level)
  })
  current<-shiny::reactive(do.call(pca_teach_lab_data,settings()))
  bootstrap_settings<-shiny::reactive(c(settings(),list(nboot=input$nboot,seed=input$seed)))
  snapshot<-shiny::reactiveVal(NULL); status<-shiny::reactiveVal("No bootstrap run yet.")
  shiny::observeEvent(input$run_boot,{
    snapshot(NULL);status("Running local calculation.")
    s<-bootstrap_settings()
    tryCatch({
      if(is.null(s$nboot)||!is.numeric(s$nboot)||length(s$nboot)!=1L||!is.finite(s$nboot)||s$nboot<10L) .pca_stop("At least 10 attempts are required for this lesson.")
      a<-shiny::withProgress(message="Whole-block bootstrap",value=0.5,do.call(pca_teach_lab_data,s))
      snapshot(list(settings=s,result=a));status("Bootstrap completed.")
    },error=function(e) status(paste("Bootstrap failed:",conditionMessage(e))))
  },ignoreInit=TRUE)
  committed<-shiny::reactive({
    a<-snapshot();shiny::validate(shiny::need(!is.null(a),status()))
    shiny::validate(shiny::need(identical(a$settings,bootstrap_settings()),"Settings changed; rerun bootstrap."));a$result
  })
  output$boot_status<-shiny::renderText({a<-snapshot();if(!is.null(a)&&!identical(a$settings,bootstrap_settings())) "Settings changed; rerun bootstrap." else status()})
  output$projection<-shiny::renderPlot({
    p<-current()$projection; z<-p$points; q<-p$foot; v<-p$direction
    r<-max(abs(c(z,q))); graphics::plot(z[,1],z[,2],xlim=c(-r,r),ylim=c(-r,r),asp=1,pch=19,xlab=colnames(z)[1],ylab=colnames(z)[2],main="Projection onto a unit direction")
    graphics::abline(h=0,v=0,col="grey80");graphics::segments(-r*v[1],-r*v[2],r*v[1],r*v[2],col="#0072B2",lwd=2)
    graphics::segments(z[,1],z[,2],q[,1],q[,2],col="grey55",lty=2);graphics::points(q[,1],q[,2],pch=1,col="#0072B2")
  })
  output$variance_curve<-shiny::renderPlot({p<-current()$projection;graphics::plot(p$curve,type="l",xlab="Angle (degrees)",ylab="Projected sample variance",col="#0072B2");graphics::abline(h=p$maximum,lty=2);graphics::points(input$angle,p$variance,pch=19,col="#D55E00")})
  output$projection_text<-shiny::renderText({p<-current()$projection;sprintf("Sample variance = %.6g\nRayleigh quotient = %.6g\nMaximum planar variance = %.6g",p$variance,p$rayleigh,p$maximum)})
  output$spectrum<-shiny::renderTable({a<-current()$algebra;data.frame(PC=1:4,Eigenvalue=a$eigenvalues,Singular_value=a$singular_values,SVD_eigenvalue=a$svd_eigenvalues,PVE=a$eigenvalues/sum(a$eigenvalues))},digits=5)
  output$covariance<-shiny::renderTable(current()$algebra$covariance,rownames=TRUE,digits=5)
  output$eigenvectors<-shiny::renderTable(current()$algebra$eigenvectors,rownames=TRUE,digits=5)
  output$algebra<-shiny::renderPrint({a<-current()$algebra;unlist(a[c("eigen_residual","score_residual","orthogonality_residual")])})
  output$tie_demo<-shiny::renderPrint({shiny::req(input$gap,!is.null(input$perturb));a<-.pca_teach_tied_axes(input$gap,input$perturb);print(a)})
  output$scaling_plot<-shiny::renderPlot({s<-current()$scaling;graphics::matplot(s$component,100*s[,2:3],type="b",pch=c(16,17),lty=1,col=c("#0072B2","#D55E00"),xlab="Component",ylab="Explained variance (%)",ylim=c(0,100));graphics::legend("topright",c("Covariance","Correlation"),col=c("#0072B2","#D55E00"),pch=c(16,17),lty=1,bty="n")})
  output$reconstruction<-shiny::renderPlot({r<-current()$reconstruction;z<-r$processed;q<-r$reconstructed;graphics::plot(z[,1],z[,2],xlim=range(z[,1],q[,1]),ylim=range(z[,2],q[,2]),asp=1,pch=19,xlab=colnames(z)[1],ylab=colnames(z)[2]);graphics::segments(z[,1],z[,2],q[,1],q[,2],lty=2,col="grey50");graphics::points(q[,1],q[,2],pch=1,col="#0072B2");graphics::legend("topright",c("Observed processed","Reconstructed"),pch=c(19,1),col=c("black","#0072B2"),bty="n")})
  output$errors<-shiny::renderTable(current()$reconstruction$errors,digits=6)
  output$residuals<-shiny::renderTable({r<-current()$reconstruction$rows; r[order(-r$squared_residual),,drop=FALSE]},digits=5)
  output$source_table<-shiny::renderTable({d<-current()$data;cbind(d$metadata,as.data.frame(d$data))},digits=4)
  output$individual_plot<-shiny::renderPlot(print(pca_plot_experiment(current()$individual,view="combined",labels="profiles")))
  output$means_plot<-shiny::renderPlot(print(pca_plot_experiment(current()$means,view="combined",links=TRUE,labels="profiles")))
  output$cluster_scores<-shiny::renderPlot(print(pca_plot_cluster(current()$cluster,"scores")))
  output$dendrogram<-shiny::renderPlot(print(pca_plot_cluster(current()$cluster,"dendrogram")))
  output$cluster_table<-shiny::renderTable(current()$cluster$membership)
  output$oc_plot<-shiny::renderPlot({a<-current();shiny::validate(shiny::need(!is.null(a$oc),"Enable unit variance scaling for OC."));print(pca_plot_oc(a$fit,cutoff=a$settings$cutoff,metric="contribution_pct"))})
  output$oc_table<-shiny::renderTable({a<-current()$oc;shiny::validate(shiny::need(!is.null(a),"Enable unit variance scaling for OC."));a$axis[,c("variable","component","eigenvector_threshold","correlation_margin","selected")]},digits=4)
  output$boot_ledger<-shiny::renderTable(committed()$aligned$ledger)
  output$boot_contribution<-shiny::renderPlot(print(pca_plot_variable(committed()$bootstrap_metrics,metric="contribution_pct")))
  output$boot_frequency<-shiny::renderTable({a<-committed();shiny::validate(shiny::need(!is.null(a$bootstrap_oc),"OC requires unit variance scaling."));a$bootstrap_oc$axis[a$bootstrap_oc$axis$cutoff==a$settings$cutoff,c("variable","component","observed_selected","n_selected","n_eligible","selection_frequency","monte_carlo_se")]},digits=4)
  if(requireNamespace("plotly",quietly=TRUE)) output$plot3d<-plotly::renderPlotly(pca_plot_3d(current()$fit,type="experimental",view="combined",links=TRUE))
  output$feedback<-shiny::renderText({shiny::req(input$check>0);ans<-c(input$q1,input$q2,input$q3,input$q4,input$q5);shiny::validate(shiny::need(length(ans)==5L&&all(nzchar(ans)),"Answer all five questions."));correct<-c("a","b","c","a","b");explain<-c("Positive unit conversion cancels after standardization.","Orthogonal low-rank error cannot increase.","OC is descriptive, not a treatment test.","Whole blocks retain treatment cells together.","A joint subspace may be stable despite axis rotation.");paste(c(sprintf("Score: %d/5",sum(ans==correct)),paste0(1:5,". ",ifelse(ans==correct,"Correct. ","Review. "),explain)),collapse="\n")})
  output$worksheet<-shiny::downloadHandler(filename=function() "pcaLab_teaching_calculation.R",content=function(file){s<-settings();writeLines(c("# Constructed teaching data, not field evidence.","library(pcaLab)","settings <-",capture.output(dput(s)),"a <- do.call(pca_teach_lab_data, settings)","a$algebra", "a$reconstruction$errors","sessionInfo()"),file)})
}
