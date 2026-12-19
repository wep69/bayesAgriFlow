.baf_visual_palette <- function(palette) {
  accessible <- c("#0072B2","#D55E00","#009E73","#CC79A7","#000000","#E69F00")
  if (is.null(palette)) palette <- "accessible"
  if (length(palette)==1L && is.character(palette) &&
      palette %in% c("accessible","viridis","gray")) {
    if (palette=="accessible") return(list(series=accessible,
      map=grDevices::hcl.colors(5,"viridis"), band="#CDE8F6"))
    series <- grDevices::hcl.colors(6,if (palette=="gray") "Grays" else "viridis")
    return(list(series=series,map=grDevices::hcl.colors(5,
      if (palette=="gray") "Grays" else "viridis"),band=grDevices::adjustcolor(series[3],alpha.f=.22)))
  }
  if (!is.character(palette) || length(palette)<2L || anyNA(palette) ||
      !all(grepl("^#[[:xdigit:]]{6}$",palette)))
    stop("Use accessible, viridis, gray or at least two #RRGGBB colors / Use uma paleta v\u00e1lida.",call.=FALSE)
  list(series=palette,map=grDevices::colorRampPalette(palette)(5),
       band=grDevices::adjustcolor(palette[1],alpha.f=.22))
}

#' Plot draws or prediction summaries without fitting a model
#'
#' @param x Numeric vector of draws (density, optimum, pareto), matrix of
#'   simultaneous draws by treatment (forest, interval, rank, best), parameter
#'   (pairs) or chain (trace, ranks). For prior, supply a named list with
#'   prior and posterior vectors on one scale. For prior_ppc or ppc supply
#'   a list with observed vector, replicated matrix (draws by observation)
#'   and optional group vector. Curve takes a data frame with x, mean, lower,
#'   upper. Map and surface take x, y and the column named by metric.
#' @param type Plot name. Rank gives treatment ranks, ranks compares chains.
#' @param lang Label language, pt or en.
#' @param rope Optional lower and upper limits on the plotted scale.
#' @param file Optional PDF, SVG (Cairo), PNG or TIFF output path.
#' @param metric Column for point maps, e.g. mean, sd or exceedance.
#' @param maximize Whether larger outcomes are preferred.
#' @param label Quantity including units on the supplied scale.
#' @param dpi Raster resolution.
#' @param alt Optional alternative text.
#' @param palette Optional palette name (accessible, viridis, gray) or a vector
#'   of at least two hexadecimal RGB colors. The default preserves the original
#'   series colors and viridis map colors. Custom map colors are interpolated.
#' @return Invisible bayes_visual object containing inputs, summaries and alt text.
#' @details Forest intervals are equal-tailed 95 percent intervals. Best splits
#' ties equally. Rank uses average ranks. Predictive checks compare observed
#' means to replicated means. Map coordinates must use comparable units.
#' @export
#' @examples
#' # Example 1: posterior density with a ROPE band
#' set.seed(1)
#' bayes_visual(stats::rnorm(500, mean = 0.4), "density",
#'              rope = c(-0.2, 0.2))$summary
#' # Example 2: probability each treatment is best, from joint draws
#' draws <- cbind(A = stats::rnorm(500), B = stats::rnorm(500, 0.5),
#'                C = stats::rnorm(500, 0.2))
#' bayes_visual(draws, "best")$summary
#' # Example 3: forest intervals for the same joint draws
#' bayes_visual(draws, "forest")$summary
bayes_visual <- function(x, type = "density", lang = "pt", rope = NULL,
                         file = NULL, metric = "mean", maximize = TRUE,
                         label = NULL, dpi = 600, alt = NULL, palette = NULL) {
  lang <- match.arg(lang, c("pt","en"))
  tr <- function(pt,en) if (lang == "pt") pt else en
  titles <- tr(c("Densidade","Distribui\u00e7\u00e3o do \u00f3timo","Pareto k","Intervalos",
    "Efeitos e intervalos","Posi\u00e7\u00e3o posterior","Probabilidade de ser melhor",
    "Tra\u00e7os","Ranks por cadeia","Pares","Prior e posteriori",
    "M\u00e9dia preditiva a priori","M\u00e9dia preditiva a posteriori","Curva",
    "Mapa","Superf\u00edcie"),
    c("Density","Optimum distribution","Pareto k","Intervals","Forest",
    "Posterior rank","Probability of being best","Trace","Ranks by chain",
    "Pairs","Prior and posterior","Prior predictive mean",
    "Posterior predictive mean","Curve","Map","Surface"))
  types <- c("density","optimum","pareto","interval","forest","rank","best",
             "trace","ranks","pairs","prior","prior_ppc","ppc","curve","map","surface")
  type <- match.arg(type, types)
  title <- titles[match(type,types)]
  check <- function(ok) if (!isTRUE(ok)) stop(tr(
    "Dados inv\u00e1lidos. Confira dimens\u00f5es, valores finitos e escalas em ?bayes_visual.",
    "Invalid input. Check dimensions, finite values and scales in ?bayes_visual."),call.=FALSE)
  valid <- function(a) is.numeric(a) && length(a)>0 && all(is.finite(a))
  check(is.null(rope) || (valid(rope) && length(rope)==2 && rope[1]<rope[2]))
  check(is.logical(maximize) && length(maximize)==1 && !is.na(maximize))
  colorspec <- .baf_visual_palette(palette)
  pal <- colorspec$series
  blue <- pal[1]
  red <- pal[2]
  if (is.null(label)) label <- if (type %in% c("map","surface")) metric else tr("Valor","Value")
  if (!is.null(file)) {
    ext <- tolower(sub("^.*\\.","",file))
    switch(ext, pdf=grDevices::pdf(file,width=8,height=5),
           svg=grDevices::svg(file,width=8,height=5),
           png=grDevices::png(file,width=8,height=5,units="in",res=dpi),
           tiff=grDevices::tiff(file,width=8,height=5,units="in",res=dpi,compression="lzw"),
           stop(tr("Use PDF, SVG, PNG ou TIFF.","Use PDF, SVG, PNG or TIFF.")))
    on.exit(grDevices::dev.off())
  }
  z <- x
  if (type %in% c("curve","map","surface")) {
    curveplot <- type=="curve"
    cols <- if (curveplot) c("x","mean","lower","upper") else c("x","y",metric)
    check(is.data.frame(x) && all(cols %in% names(x)) && all(vapply(x[cols],valid,logical(1))))
    if (curveplot) {
      check(all(x$lower<=x$upper) && !anyDuplicated(x$x))
      z <- x[order(x$x),cols,drop=FALSE]
      graphics::plot(z$x,z$mean,type="n",ylim=range(z[2:4]),main=title,xlab="x",ylab=label)
      graphics::polygon(c(z$x,rev(z$x)),c(z$lower,rev(z$upper)),border=NA,col=colorspec$band)
      graphics::lines(z$x,z$mean,col=blue,lwd=2,type="b",pch=16)
    } else {
      a <- x[[metric]]
      if (metric=="exceedance") check(all(a>=0 & a<=1))
      if (metric=="sd") check(all(a>=0))
      colors <- colorspec$map
      bins <- cut(a,5,include.lowest=TRUE)
      graphics::plot(x$x,x$y,pch=15,cex=1.6,col=colors[as.integer(bins)],
                     asp=1,main=paste(title,label),xlab="x",ylab="y")
      graphics::legend("topright",levels(bins),col=colors,pch=15,cex=.7,bg="white")
    }
  } else if (type %in% c("density","optimum","prior","pareto")) {
    if (type=="pareto") {
      check(valid(x) && is.null(dim(x)))
      graphics::plot(x,type="h",main=title,xlab=tr("Caso","Case"),ylab="k",col=blue)
    } else {
      a <- if (type=="prior") x[c("prior","posterior")] else list(x)
      check(length(a)>0 && all(vapply(a,function(b) valid(b) && length(b)>1 && is.null(dim(b)),logical(1))))
      d <- lapply(a,stats::density)
      graphics::plot(d[[1]],xlim=range(c(rope,unlist(lapply(d,"[[","x")))),
        ylim=range(c(0,unlist(lapply(d,"[[","y")))),main=title,xlab=label,
        ylab=tr("Densidade","Density"),col=blue,lwd=2)
      if (length(d)==2) {
        graphics::lines(d[[2]],col=red,lty=2,lwd=2)
        graphics::legend("topright",names(a),col=pal[1:2],lty=1:2)
      }
      if (!is.null(rope)) graphics::abline(v=rope,lty=3)
    }
  } else if (type %in% c("prior_ppc","ppc")) {
    y <- x$observed
    m <- x$replicated
    g <- if (is.null(x$group)) rep("Global",length(y)) else x$group
    check(valid(y) && is.matrix(m) && valid(m) && ncol(m)==length(y) &&
          length(g)==length(y) && !anyNA(g))
    idx <- split(seq_along(y),g,drop=TRUE)
    z <- lapply(idx,function(i) rowMeans(m[,i,drop=FALSE]))
    graphics::boxplot(z,main=title,ylab=label,col=colorspec$band,ylim=range(c(y,unlist(z))))
    graphics::points(seq_along(idx),vapply(idx,function(i) mean(y[i]),numeric(1)),col=red,pch=18)
    graphics::legend("topright",tr("Observado","Observed"),col=red,pch=18)
  } else {
    x <- as.matrix(x)
    check(valid(x) && nrow(x)>1 && ncol(x)>0)
    if (is.null(colnames(x))) colnames(x) <- paste0("V",seq_len(ncol(x)))
    nc <- ncol(x)
    z <- x
    if (type=="pairs") {
      check(nc>=2)
      graphics::pairs(x,col=blue,main=title)
    } else if (type %in% c("trace","ranks")) {
      if (type=="ranks") {
        r <- matrix(rank(x),nrow=nrow(x))
        z <- apply(r,2,function(b) tabulate(ceiling(10*b/length(r)),nbins=10))
      }
      graphics::matplot(z,type="l",col=pal,lty=seq_len(nc)%%6+1,
        xlab=if(type=="trace") tr("Itera\u00e7\u00e3o","Iteration") else tr("Classe","Bin"),
        ylab=if(type=="trace") label else "n",main=title)
      graphics::legend("topright",colnames(x),col=rep_len(pal,nc),lty=seq_len(nc)%%6+1,cex=.7)
    } else if (type %in% c("rank","best")) {
      a <- if (maximize) -x else x
      if (type=="best") {
        winners <- a==apply(a,1,min)
        z <- colMeans(winners/rowSums(winners))
        graphics::barplot(z,ylim=c(0,1),main=title,col=blue)
      } else {
        z <- matrix(apply(a,1,rank),ncol=nc,byrow=TRUE,dimnames=list(NULL,colnames(x)))
        graphics::boxplot(z,col=colorspec$band,main=title)
      }
    } else {
      z <- t(apply(x,2,stats::quantile,probs=c(.025,.5,.975)))
      labs <- colnames(x)
      old_mar <- graphics::par("mar")
      if (is.null(file)) on.exit(graphics::par(mar=old_mar),add=TRUE)
      graphics::par(mar=pmax(old_mar,c(4,4,3,if (is.null(rope)) 2 else 5)))
      if (!is.null(rope)) {
        z <- cbind(z,ROPE=colMeans(x>=rope[1] & x<=rope[2]))
        labs <- paste(labs,sprintf("ROPE %.1f%%",100*z[,4]))
      }
      i <- seq_len(nc)
      graphics::plot(z[,2],i,xlim=range(c(z[,1:3],rope)),yaxt="n",ylab="",xlab=label,
                     main=paste(title,"95%"),pch=16,col=blue)
      graphics::axis(2,i,colnames(x),las=1)
      graphics::segments(z[,1],i,z[,3],i,col=blue,lwd=2)
      if (!is.null(rope)) {
        graphics::abline(v=rope,lty=3,col=red)
        graphics::axis(4,i,sprintf("%.1f%%",100*z[,4]),las=1,cex.axis=.7)
        graphics::mtext("ROPE",side=4,line=3.4)
      }
    }
  }
  hover <- NULL
  if (type %in% c("curve","map","surface")) {
    xx <- graphics::grconvertX(z$x, "user", "ndc")
    yy <- graphics::grconvertY(if (type=="curve") z$mean else z$y,"user","ndc")
    hover <- data.frame(x=xx,y=1-yy,tip=apply(z[cols],1,function(a)
      paste(cols,trimws(a),sep=" = ",collapse=", ")))
  }
  if (is.null(alt)) alt <- paste(title,label,tr("Dimens\u00f5es","Dimensions"),
    paste(if (is.null(dim(z))) length(z) else dim(z),collapse=" x "))
  invisible(structure(list(type=type,x=x,summary=z,alt=alt,lang=lang,
                           metric=metric,rope=rope,hover=hover,maximize=maximize,label=label,
                           palette=palette,colors=colorspec),class="bayes_visual"))
}

#' Export an offline interactive companion
#'
#' @param v Object returned by bayes_visual.
#' @param file Output HTML path. Includes supplied draws for interactive use.
#' @return Invisible file path.
#' @details Requires Cairo SVG support. Curves and maps include hover values.
#' Draws have adjustable ROPE bounds. Prior shifts and scale changes are
#' illustrative affine transformations of supplied draws, without refitting.
#' @export
#' @examples
#' # Example 1: offline HTML explorer for a density visual
#' set.seed(1)
#' v <- bayes_visual(stats::rnorm(500, mean = 0.4), "density",
#'                   rope = c(-0.2, 0.2))
#' bayes_explore(v, tempfile(fileext = ".html"))
#' # Example 2: explorer for treatment-best probabilities
#' draws <- cbind(A = stats::rnorm(500), B = stats::rnorm(500, 0.5))
#' bayes_explore(bayes_visual(draws, "best"), tempfile(fileext = ".html"))
#' # Example 3: the file is self-contained and can be shared as-is
#' f <- tempfile(fileext = ".html")
#' bayes_explore(v, f)
#' file.exists(f) && file.info(f)$size > 0
bayes_explore <- function(v, file = "plot.html") {
  stopifnot(inherits(v,"bayes_visual"))
  esc <- function(a) gsub(">","&gt;",gsub("<","&lt;",gsub("&","&amp;",a,fixed=TRUE),fixed=TRUE),fixed=TRUE)
  tr <- function(pt,en) if (v$lang=="pt") pt else en
  tmp <- tempfile(fileext=".svg")
  on.exit(unlink(tmp))
  w <- bayes_visual(v$x,v$type,v$lang,v$rope,tmp,v$metric,v$maximize,v$label,
                    palette=v$palette)
  svg <- readLines(tmp,warn=FALSE)
  svg <- svg[seq.int(grep("^<svg ",svg)[1],length(svg)-1L)]
  h <- w$hover
  tips <- if (nrow(as.data.frame(h))>0) sprintf(
    '<circle cx="%.5f" cy="%.5f" r="6" fill="transparent" tabindex="0"><title>%s</title></circle>',
    576*h$x,360*h$y,esc(h$tip))
  html <- c('<!doctype html>',sprintf('<html lang="%s">',v$lang),
    '<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">',
    paste0('<title>',esc(v$alt),'</title>'),
    '<style>body{max-width:830px;margin:auto;padding:1em;font:17px system-ui;color:#17324a}svg{width:100%;height:auto}circle:hover,circle:focus{fill:#d55e00}label{display:block;padding:.4em}output{font-weight:bold;color:#0072b2}input{width:50%}</style>',
    '<body><figure>',svg,tips,'</svg><figcaption>',esc(v$alt),'</figcaption></figure>')
  a <- switch(v$type, prior=v$x[c("prior","posterior")], density=list(v$x),
              optimum=list(v$x),forest=,interval=,rank=,best=as.list(as.data.frame(v$x)),
              ppc=,prior_ppc=v$summary,NULL)
  if (length(a)) {
    nums <- function(x) paste0("[",paste(sprintf("%.17g",x),collapse=","),"]")
    r <- range(c(unlist(a),v$rope))
    span <- if (diff(r)==0) 1 else diff(r)
    lim <- if (is.null(v$rope)) r else v$rope
    if (is.null(names(a))) names(a) <- v$type
    slider <- function(id,lab,min,max,val) sprintf(
      '<label>%s <input type="range" id="%s" min="%.17g" max="%.17g" step="any" value="%.17g"></label>',
      lab,id,min,max,val)
    html <- c(html,'<section><h2>ROPE</h2>',
      tr("Probabilidades por s\u00e9rie original. Limites iniciais sem ROPE usam a amplitude observada.",
         "Probabilities by original series. Without a ROPE, bounds start at the observed range."),
      slider("lo",tr("Inferior","Lower"),r[1]-span,r[2]+span,lim[1]),
      slider("hi",tr("Superior","Upper"),r[1]-span,r[2]+span,lim[2]),
      if (v$type=="prior") c(tr("Simula\u00e7\u00e3o did\u00e1tica da prior na escala fornecida. A posteriori e a figura original permanecem fixas.",
         "Teaching simulation on the supplied prior scale. Posterior and original figure stay fixed."),
        slider("shift",tr("Deslocamento","Shift"),-span,span,0),
        slider("scale",tr("Escala","Scale"),.05,3,1)),
      '<p id="bounds"></p>',
      paste0('<p>',esc(names(a)),' <output></output></p>'),
      '<script>',paste0("const data=[",paste(vapply(a,nums,character(1)),collapse=","),"];"),
      'const val=id=>Number(document.getElementById(id).value);
function update(){
const l=Math.min(val("lo"),val("hi")),u=Math.max(val("lo"),val("hi"));
const prior=document.getElementById("shift");
document.getElementById("bounds").textContent="["+l.toPrecision(5)+", "+u.toPrecision(5)+"]"+(prior?" | + "+val("shift").toPrecision(4)+" | x "+val("scale").toPrecision(4):"");
document.querySelectorAll("output").forEach((o,i)=>{
const x=data[i],m=x.reduce((s,y)=>s+y/x.length,0);
let below=0,above=0;
for(let y of x){if(prior && i===0)y=m+(y-m)*val("scale")+val("shift");below+=y<l;above+=y>u;}
const p=n=>(100*n/x.length).toFixed(2)+"%";
o.textContent="< "+p(below)+" | ROPE "+p(x.length-below-above)+" | > "+p(above);
});}
document.addEventListener("input",update);update();</script></section>')
  }
  if (v$type=="prior") html <- c(html,.baf_explore_prior(v,esc,tr))
  if (v$type %in% c("map","surface")) html <- c(html,.baf_explore_map(v,esc,tr))
  writeLines(enc2utf8(c(html,"</body></html>")),file,useBytes=TRUE)
  invisible(file)
}

# Numeric arrays only. Labels are escaped separately as HTML text.
.baf_visual_js <- function(x) paste0("[",paste(sprintf("%.17g",x),collapse=","),"]")

.baf_explore_prior <- function(v, esc, tr) {
  a <- v$x[c("prior","posterior")]
  d <- lapply(a,stats::density)
  colors <- .baf_visual_palette(v$palette)$series
  rope <- if (is.null(v$rope)) range(unlist(a)) else v$rope
  r <- range(c(unlist(a),rope))
  span <- if (diff(r)==0) 1 else diff(r)
  series <- vapply(d,function(z) paste0("{x:",.baf_visual_js(z$x),
    ",y:",.baf_visual_js(z$y),"}"),character(1))
  c('<section><h2>',tr("Densidades interativas","Interactive densities"),'</h2>',
    '<p>',tr("A prior \u00e9 deslocada e reescalada por transforma\u00e7\u00e3o afim. A posterior permanece a do ajuste original. O painel mostra densidades estimadas dos sorteios.",
              "The prior is shifted and rescaled by an affine transformation. The posterior remains from the original fit. The panel shows estimated draw densities."),'</p>',
    '<svg id="density-panel" viewBox="0 0 720 340" role="img" aria-label="',tr("Densidades a priori e posteriori","Prior and posterior densities"),'"></svg>',
    '<script>',
    paste0("const den=[",paste(series,collapse=","),"];"),
    paste0("const means=", .baf_visual_js(vapply(a,mean,numeric(1))),";"),
    paste0("const denColors=['",colors[1],"','",colors[2],"'];"),
    'const svgNS="http://www.w3.org/2000/svg";
function nodeSVG(tag,attrs,txt){const el=document.createElementNS(svgNS,tag);
for(const k in attrs)el.setAttribute(k,attrs[k]);if(txt!==undefined)el.textContent=txt;return el;}
function drawDensity(){
const svg=document.getElementById("density-panel");svg.replaceChildren();
const shift=Number(document.getElementById("shift").value),scale=Number(document.getElementById("scale").value);
const curves=den.map((d,i)=>({x:d.x.map(x=>i===0?means[0]+(x-means[0])*scale+shift:x),y:d.y.map(y=>i===0?y/scale:y)}));
const lo=Number(document.getElementById("lo").value),hi=Number(document.getElementById("hi").value);
const xmin=Math.min(lo,hi,...curves.flatMap(d=>d.x)),xmax=Math.max(lo,hi,...curves.flatMap(d=>d.x));
const ymax=Math.max(1e-12,...curves.flatMap(d=>d.y));
const X=x=>60+620*(x-xmin)/(xmax-xmin||1),Y=y=>278-238*y/ymax;
const add=(tag,attrs,txt)=>svg.appendChild(nodeSVG(tag,attrs,txt));
add("rect",{x:X(Math.min(lo,hi)),y:40,width:Math.abs(X(hi)-X(lo)),height:238,fill:"#dddddd",opacity:.65});
add("path",{d:"M60 40 V278 H680",stroke:"#333",fill:"none"});
for(let i=0;i<=5;i++){const x=xmin+(xmax-xmin)*i/5;
add("text",{x:X(x),y:297,"text-anchor":"middle","font-size":12},x.toPrecision(3));}
curves.forEach((d,i)=>{const path=d.x.map((x,j)=>(j?"L":"M")+X(x)+" "+Y(d.y[j])).join(" ");
add("path",{d:path,stroke:denColors[i],"stroke-width":2.5,fill:"none","stroke-dasharray":i?"6 3":"none"});});
add("text",{x:65,y:22,fill:denColors[0],"font-size":14},"Prior");
add("text",{x:150,y:22,fill:denColors[1],"font-size":14},"Posterior");
add("text",{x:610,y:22,fill:"#333","font-size":14},"ROPE");
}
document.addEventListener("input",drawDensity);drawDensity();</script></section>')
}

.baf_explore_map <- function(v, esc, tr) {
  x <- v$x
  metrics <- intersect(unique(c(v$metric,"mean","sd","exceedance")),names(x))
  metrics <- Filter(function(m) is.numeric(x[[m]]) && all(is.finite(x[[m]])) &&
    (m!="sd" || all(x[[m]]>=0)) &&
    (m!="exceedance" || all(x[[m]]>=0 & x[[m]]<=1)),metrics)
  if (!length(metrics)) return(character())
  colors <- .baf_visual_palette(v$palette)$map
  options <- paste0("<option>",esc(metrics),"</option>")
  values <- vapply(metrics,function(m) .baf_visual_js(x[[m]]),character(1))
  rows <- vapply(seq_len(nrow(x)),function(i) paste0("<tr><td>",i,"</td><td>",
    sprintf("%.8g",x$x[i]),"</td><td>",sprintf("%.8g",x$y[i]),"</td>",
    paste0("<td>",sprintf("%.8g",vapply(metrics,function(m) x[[m]][i],numeric(1))),"</td>",collapse=""),
    "</tr>"),character(1))
  c('<section><h2>',tr("Mapa interativo","Interactive map"),'</h2>',
    '<p>',tr("Pontos nas coordenadas fornecidas. A escala \u00e9 igual nos dois eixos. N\u00e3o h\u00e1 interpola\u00e7\u00e3o ou transforma\u00e7\u00e3o de coordenadas.",
              "Points use the supplied coordinates. Both axes have equal scale. No interpolation or coordinate transformation is applied."),'</p>',
    '<label>',tr("Vari\u00e1vel","Metric"),' <select id="map-metric">',options,'</select></label>',
    '<svg id="map-panel" viewBox="0 0 720 380" role="group" aria-label="',tr("Mapa de pontos","Point map"),'"></svg>',
    '<output id="map-info" aria-live="polite">',tr("Selecione um ponto para consultar os valores.","Select a point to inspect its values."),'</output>',
    '<details><summary>',tr("Tabela dos pontos","Point table"),'</summary><table><thead><tr><th>ID</th><th>x</th><th>y</th>',
    paste0("<th>",esc(metrics),"</th>",collapse=""),'</tr></thead><tbody>',rows,'</tbody></table></details>',
    '<script>',paste0("const mapX=", .baf_visual_js(x$x),", mapY=", .baf_visual_js(x$y),
      ", mapValues=[",paste(values,collapse=","),"];"),
    paste0("const mapColors=[",paste0("'",colors,"'",collapse=","),"];"),
    'const mapNS="http://www.w3.org/2000/svg";
function drawMap(){
const svg=document.getElementById("map-panel"),sel=document.getElementById("map-metric");
svg.replaceChildren();const z=mapValues[sel.selectedIndex],metric=sel.options[sel.selectedIndex].text;
const xmin=Math.min(...mapX),xmax=Math.max(...mapX),ymin=Math.min(...mapY),ymax=Math.max(...mapY);
const scale=Math.min(490/(xmax-xmin||1),280/(ymax-ymin||1));
const X=x=>290+(x-(xmin+xmax)/2)*scale,Y=y=>165-(y-(ymin+ymax)/2)*scale;
const add=(tag,attrs,txt)=>{const el=document.createElementNS(mapNS,tag);
for(const k in attrs)el.setAttribute(k,attrs[k]);if(txt!==undefined)el.textContent=txt;svg.appendChild(el);return el;};
const lo=Math.min(...z),hi=Math.max(...z);
add("rect",{x:40,y:15,width:500,height:300,fill:"#f5f5f5",stroke:"#555"});
z.forEach((v,i)=>{const j=hi===lo?2:Math.min(4,Math.floor(5*(v-lo)/(hi-lo)));
const tip=String(i+1)+" | x "+mapX[i]+" | y "+mapY[i]+" | "+metric+" "+v;
const c=add("circle",{cx:X(mapX[i]),cy:Y(mapY[i]),r:5,fill:mapColors[j],stroke:"#222",tabindex:0,"aria-label":tip});
const show=()=>document.getElementById("map-info").textContent=tip;
c.addEventListener("focus",show);c.addEventListener("mouseenter",show);c.addEventListener("click",show);
});
add("text",{x:290,y:345,"text-anchor":"middle"},"x");
add("text",{x:18,y:165},"y");
add("text",{x:555,y:22,"font-size":13},metric);
mapColors.forEach((c,i)=>{add("rect",{x:555,y:35+i*46,width:18,height:40,fill:c,stroke:"#555"});
const a=lo+(hi-lo)*i/5,b=lo+(hi-lo)*(i+1)/5;
add("text",{x:578,y:57+i*46,"font-size":11},a.toPrecision(3)+" to "+b.toPrecision(3));});
}
document.getElementById("map-metric").addEventListener("change",drawMap);drawMap();</script></section>')
}
