# Advanced experimental designs and Bayesian response-surface workflows -----
# Added in bayesAgriFlow 1.1.0. Core design geometry remains dependency-light.

.baf_rsm_clean_factor_names <- function(factors) {
  if (length(factors) == 1L && is.numeric(factors)) {
    k <- as.integer(factors)
    if (!is.finite(k) || k < 1L) .baf_stop("Numeric 'factors' must be a positive integer.")
    return(paste0("x", seq_len(k)))
  }
  factors <- as.character(factors)
  if (!length(factors) || any(!nzchar(factors))) .baf_stop("'factors' must contain non-empty names.")
  if (anyDuplicated(factors)) .baf_stop("Factor names must be unique.")
  make.names(factors, unique = TRUE)
}

.baf_rsm_expand_grid <- function(levels, k, factors) {
  z <- do.call(expand.grid, c(rep(list(levels), k), KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE))
  names(z) <- factors
  z
}

.baf_rsm_alpha <- function(alpha, k) {
  if (is.character(alpha)) {
    alpha <- match.arg(alpha, c("rotatable"))
    return((2^k)^(1/4))
  }
  alpha <- as.numeric(alpha)
  if (length(alpha) != 1L || !is.finite(alpha) || alpha <= 0) .baf_stop("'alpha' must be 'rotatable' or one positive number.")
  alpha
}

.baf_rsm_bounds_matrix <- function(bounds, factors) {
  if (is.null(bounds)) return(NULL)
  if (is.list(bounds)) {
    if (is.null(names(bounds))) .baf_stop("List 'bounds' must be named by factor.")
    miss <- setdiff(factors, names(bounds))
    if (length(miss)) .baf_stop("Bounds are missing factor(s): ", paste(miss, collapse = ", "))
    m <- do.call(rbind, lapply(factors, function(f) as.numeric(bounds[[f]])))
  } else {
    m <- as.matrix(bounds)
    if (nrow(m) != length(factors) && ncol(m) == length(factors)) m <- t(m)
    if (nrow(m) != length(factors)) .baf_stop("'bounds' must provide one row or list element per factor.")
  }
  if (ncol(m) != 2L || any(!is.finite(m)) || any(m[, 1] >= m[, 2])) {
    .baf_stop("Each factor bound must contain two finite increasing values.")
  }
  rownames(m) <- factors
  colnames(m) <- c("low", "high")
  m
}

.baf_rsm_decode <- function(coded, bounds) {
  if (is.null(bounds)) return(coded)
  out <- coded
  for (f in rownames(bounds)) {
    center <- mean(bounds[f, ])
    half <- diff(bounds[f, ]) / 2
    out[[f]] <- center + half * coded[[f]]
  }
  out
}

.baf_new_rsm_design <- function(runs, factors, design_type, alpha = NA_real_,
                                bounds = NULL, randomized = FALSE,
                                seed = NA_integer_, metadata = list()) {
  if (!is.data.frame(runs)) .baf_stop("'runs' must be a data frame.")
  factors <- .baf_validate_columns(runs, factors, "factors", allow_null = FALSE)
  if (any(!vapply(runs[factors], is.numeric, logical(1)))) .baf_stop("Response-surface factors must be numeric.")
  out <- list(
    runs = runs,
    factors = factors,
    design_type = design_type,
    alpha = alpha,
    bounds = bounds,
    randomized = isTRUE(randomized),
    seed = seed,
    metadata = metadata,
    version = "1.3.0"
  )
  class(out) <- "bayes_rsm_design"
  out
}

#' Generate a central composite design for Bayesian response-surface work
#'
#' Generates circumscribed, face-centered, or inscribed central composite
#' designs. Coded levels are retained as the canonical design coordinates;
#' optional natural-scale bounds map coded -1 and +1 to the factorial low and
#' high settings. No response is simulated by this constructor.
#'
#' @param factors Factor names or a positive integer number of factors.
#' @param center_points Number of center-point replicates.
#' @param type CCD geometry: circumscribed, face-centered, or inscribed.
#' @param alpha Rotatable axial distance or a positive numeric distance.
#' @param bounds Optional named list or matrix of natural-scale low/high bounds.
#' @param randomize Randomize run order.
#' @param seed Random seed used only when randomizing.
#' @return A `bayes_rsm_design`.
#' @export
#' @noRd
#' @examples
#' # Example 1: two-factor rotatable CCD
#' bayes_ccd(c("N", "P"), center_points = 5)
#' # Example 2: face-centered CCD
#' bayes_ccd(3, type = "face_centered", center_points = 4)
#' # Example 3: natural-scale factor bounds
#' bayes_ccd(c("N", "P"), bounds = list(N = c(40, 200), P = c(20, 100)))
bayes_ccd <- function(factors, center_points = 5L,
                      type = c("circumscribed", "face_centered", "inscribed"),
                      alpha = "rotatable", bounds = NULL,
                      randomize = FALSE, seed = 20260826) {
  factors <- .baf_rsm_clean_factor_names(factors)
  k <- length(factors)
  type <- match.arg(type)
  center_points <- as.integer(center_points)
  if (!is.finite(center_points) || center_points < 1L) .baf_stop("'center_points' must be at least 1.")
  a <- .baf_rsm_alpha(alpha, k)
  factorial <- .baf_rsm_expand_grid(c(-1, 1), k, factors)
  axial <- as.data.frame(matrix(0, nrow = 2L * k, ncol = k))
  names(axial) <- factors
  for (j in seq_len(k)) {
    axial[2L * j - 1L, j] <- -a
    axial[2L * j, j] <- a
  }
  if (type == "face_centered") {
    axial[] <- lapply(axial, function(x) ifelse(x < 0, -1, ifelse(x > 0, 1, 0)))
    a_used <- 1
  } else if (type == "inscribed") {
    factorial[factors] <- lapply(factorial[factors], function(x) x / a)
    axial[] <- lapply(axial, function(x) ifelse(x < 0, -1, ifelse(x > 0, 1, 0)))
    a_used <- a
  } else a_used <- a
  center <- as.data.frame(matrix(0, nrow = center_points, ncol = k))
  names(center) <- factors
  coded <- rbind(factorial, axial, center)
  coded$point_type <- c(rep("factorial", nrow(factorial)), rep("axial", nrow(axial)), rep("center", nrow(center)))
  bounds_m <- .baf_rsm_bounds_matrix(bounds, factors)
  natural <- .baf_rsm_decode(coded[factors], bounds_m)
  runs <- cbind(run_id = seq_len(nrow(coded)), natural, coded_point_type = coded$point_type)
  for (f in factors) runs[[paste0("coded_", f)]] <- coded[[f]]
  if (isTRUE(randomize)) {
    set.seed(seed)
    runs <- runs[sample(seq_len(nrow(runs))), , drop = FALSE]
    rownames(runs) <- NULL
    runs$run_id <- seq_len(nrow(runs))
  }
  .baf_new_rsm_design(
    runs = runs,
    factors = paste0("coded_", factors),
    design_type = paste0("ccd_", type), alpha = a_used, bounds = bounds_m,
    randomized = randomize, seed = seed,
    metadata = list(original_factors = factors, coded_factors = paste0("coded_", factors),
                    center_points = center_points, geometry = type,
                    coding_note = "Coded -1/+1 are factorial levels; circumscribed axial points may lie outside that cube.")
  )
}

#' Generate a Box-Behnken response-surface design
#'
#' @param factors Factor names or number of factors; at least three.
#' @param center_points Number of center-point replicates.
#' @param bounds Optional natural-scale low/high bounds.
#' @param randomize Randomize run order.
#' @param seed Random seed.
#' @return A `bayes_rsm_design`.
#' @export
#' @noRd
#' @examples
#' # Example 1: standard three-factor Box-Behnken design
#' bayes_box_behnken(c("N", "P", "K"))
#' # Example 2: four factors and six centers
#' bayes_box_behnken(4, center_points = 6)
#' # Example 3: natural bounds
#' bayes_box_behnken(c("N", "P", "K"), bounds = list(N=c(40,200), P=c(20,100), K=c(0,120)))
bayes_box_behnken <- function(factors, center_points = 3L, bounds = NULL,
                              randomize = FALSE, seed = 20260826) {
  factors <- .baf_rsm_clean_factor_names(factors)
  k <- length(factors)
  if (k < 3L) .baf_stop("A Box-Behnken design requires at least three factors.")
  center_points <- as.integer(center_points)
  if (!is.finite(center_points) || center_points < 1L) .baf_stop("'center_points' must be at least 1.")
  pairs <- utils::combn(seq_len(k), 2L, simplify = FALSE)
  blocks <- lapply(pairs, function(ix) {
    z <- matrix(0, nrow = 4L, ncol = k)
    z[, ix] <- as.matrix(expand.grid(c(-1, 1), c(-1, 1)))
    as.data.frame(z)
  })
  coded <- do.call(rbind, blocks)
  names(coded) <- factors
  center <- as.data.frame(matrix(0, nrow = center_points, ncol = k)); names(center) <- factors
  coded <- rbind(coded, center)
  coded$point_type <- c(rep("edge_midpoint", nrow(coded) - center_points), rep("center", center_points))
  bounds_m <- .baf_rsm_bounds_matrix(bounds, factors)
  natural <- .baf_rsm_decode(coded[factors], bounds_m)
  runs <- cbind(run_id = seq_len(nrow(coded)), natural, coded_point_type = coded$point_type)
  for (f in factors) runs[[paste0("coded_", f)]] <- coded[[f]]
  if (isTRUE(randomize)) {
    set.seed(seed); runs <- runs[sample(seq_len(nrow(runs))), , drop = FALSE]; rownames(runs) <- NULL; runs$run_id <- seq_len(nrow(runs))
  }
  .baf_new_rsm_design(runs, paste0("coded_", factors),
                      "box_behnken", bounds = bounds_m, randomized = randomize, seed = seed,
                      metadata = list(original_factors=factors, coded_factors=paste0("coded_", factors), center_points=center_points))
}

.baf_rsm_basis <- function(data, factors, model = c("second_order", "first_order", "pseudoquadratic"),
                           powers = 0.5, add_intercept = TRUE) {
  model <- match.arg(model)
  factors <- .baf_validate_columns(data, factors, "factors", allow_null = FALSE)
  if (any(!vapply(data[factors], is.numeric, logical(1)))) .baf_stop("RSM factors must be numeric.")
  Xparts <- list()
  term_map <- data.frame(column=character(), kind=character(), factor1=character(), factor2=character(), power1=numeric(), power2=numeric(), stringsAsFactors=FALSE)
  if (isTRUE(add_intercept)) {
    Xparts[["(Intercept)"]] <- rep(1, nrow(data))
    term_map <- rbind(term_map, data.frame(column="(Intercept)",kind="intercept",factor1="",factor2="",power1=0,power2=0))
  }
  if (model == "pseudoquadratic") {
    if (length(powers) == 1L) powers <- rep(as.numeric(powers), length(factors))
    if (length(powers) != length(factors) || any(!is.finite(powers)) || any(powers <= 0)) .baf_stop("'powers' must contain one positive finite value per factor.")
    if (any(vapply(data[factors], function(x) any(x < 0, na.rm=TRUE), logical(1)))) .baf_stop("Pseudoquadratic factors must be non-negative. Use [0, 2] coding or another non-negative scale.")
    z <- lapply(seq_along(factors), function(j) data[[factors[j]]] ^ powers[j]); names(z) <- factors
    for (j in seq_along(factors)) {
      nm <- paste0("rsmP_", factors[j]); Xparts[[nm]] <- z[[j]]
      term_map <- rbind(term_map, data.frame(column=nm,kind="linear_transformed",factor1=factors[j],factor2="",power1=powers[j],power2=0))
    }
    for (j in seq_along(factors)) {
      nm <- paste0("rsmP2_", factors[j]); Xparts[[nm]] <- z[[j]]^2
      term_map <- rbind(term_map, data.frame(column=nm,kind="pure_quadratic_transformed",factor1=factors[j],factor2="",power1=2*powers[j],power2=0))
    }
    if (length(factors) >= 2L) {
      for (ij in utils::combn(seq_along(factors), 2L, simplify=FALSE)) {
        j <- ij[1]; k <- ij[2]; nm <- paste0("rsmPI_", factors[j], "_", factors[k]); Xparts[[nm]] <- z[[j]] * z[[k]]
        term_map <- rbind(term_map, data.frame(column=nm,kind="interaction_transformed",factor1=factors[j],factor2=factors[k],power1=powers[j],power2=powers[k]))
      }
    }
  } else {
    for (f in factors) {
      nm <- paste0("rsmL_", f); Xparts[[nm]] <- data[[f]]
      term_map <- rbind(term_map, data.frame(column=nm,kind="linear",factor1=f,factor2="",power1=1,power2=0))
    }
    if (model == "second_order") {
      for (f in factors) {
        nm <- paste0("rsmQ_", f); Xparts[[nm]] <- data[[f]]^2
        term_map <- rbind(term_map, data.frame(column=nm,kind="pure_quadratic",factor1=f,factor2="",power1=2,power2=0))
      }
      if (length(factors) >= 2L) {
        for (ij in utils::combn(factors, 2L, simplify=FALSE)) {
          nm <- paste0("rsmI_", ij[1], "_", ij[2]); Xparts[[nm]] <- data[[ij[1]]] * data[[ij[2]]]
          term_map <- rbind(term_map, data.frame(column=nm,kind="interaction",factor1=ij[1],factor2=ij[2],power1=1,power2=1))
        }
      }
    }
  }
  X <- as.matrix(as.data.frame(Xparts, check.names = FALSE))
  storage.mode(X) <- "double"
  list(X=X, term_map=term_map, powers=if (model=="pseudoquadratic") setNames(powers,factors) else NULL)
}

.baf_rsm_region_points <- function(factors, region = NULL, grid_n = 7L, max_points = 5000L, seed = 20260826) {
  grid_n <- as.integer(grid_n)
  if (!is.finite(grid_n) || grid_n < 2L) .baf_stop("'grid_n' must be at least 2.")
  if (is.data.frame(region) || is.matrix(region)) {
    d <- as.data.frame(region)
    miss <- setdiff(factors, names(d))
    if (length(miss)) .baf_stop("Region points are missing factor(s): ", paste(miss, collapse=", "))
    return(d[factors])
  }
  if (is.null(region)) region <- setNames(rep(list(c(-1,1)), length(factors)), factors)
  if (!is.list(region) || is.null(names(region))) .baf_stop("'region' must be NULL, a point matrix/data frame, or a named list of bounds.")
  miss <- setdiff(factors, names(region)); if (length(miss)) .baf_stop("Region bounds are missing: ", paste(miss, collapse=", "))
  seqs <- lapply(factors, function(f) {
    b <- as.numeric(region[[f]])
    if (length(b) != 2L || any(!is.finite(b)) || b[1] >= b[2]) .baf_stop("Each region element must contain two increasing finite values.")
    seq(b[1], b[2], length.out = grid_n)
  })
  nall <- prod(vapply(seqs, length, integer(1)))
  if (nall <= max_points) {
    d <- do.call(expand.grid, c(seqs, KEEP.OUT.ATTRS=FALSE, stringsAsFactors=FALSE)); names(d) <- factors; return(d)
  }
  set.seed(seed)
  d <- as.data.frame(matrix(NA_real_, nrow=max_points, ncol=length(factors))); names(d) <- factors
  for (j in seq_along(factors)) d[[j]] <- stats::runif(max_points, min(seqs[[j]]), max(seqs[[j]]))
  d
}

.baf_rsm_information_metrics <- function(X, Xr = NULL) {
  p <- ncol(X); rank <- qr(X)$rank
  if (rank < p) return(list(rank=rank, p=p, estimable=FALSE, trace=Inf,
    determinant=0, covariance_determinant=Inf, logdet=-Inf,
    covariance_logdet=Inf, A=0, D=0, I=Inf, G=Inf, inverse=NULL))
  info <- crossprod(X)
  inv <- tryCatch(solve(info), error=function(e) NULL)
  if (is.null(inv)) return(list(rank=rank, p=p, estimable=FALSE, trace=Inf,
    determinant=0, covariance_determinant=Inf, logdet=-Inf,
    covariance_logdet=Inf, A=0, D=0, I=Inf, G=Inf, inverse=NULL))
  ld <- determinant(info, logarithm=TRUE)
  logdet <- as.numeric(ld$modulus) * ifelse(ld$sign > 0, 1, NA_real_)
  tr <- sum(diag(inv))
  A <- if (is.finite(tr) && tr > 0) p / tr else 0
  D <- if (is.finite(logdet)) exp(logdet / p) else 0
  I <- G <- NA_real_
  if (!is.null(Xr)) {
    pv <- rowSums((Xr %*% inv) * Xr)
    I <- mean(pv)
    G <- max(pv)
  }
  cov_logdet <- -logdet
  cov_det <- if (is.finite(cov_logdet) && cov_logdet < log(.Machine$double.xmax)) exp(cov_logdet) else Inf
  list(rank=rank,p=p,estimable=TRUE,trace=tr,determinant=exp(logdet),
       covariance_determinant=cov_det,logdet=logdet,covariance_logdet=cov_logdet,
       A=A,D=D,I=I,G=G,inverse=inv)
}

.baf_rsm_object_data <- function(design, factors = NULL) {
  if (inherits(design, "bayes_rsm_design")) return(list(data=design$runs, factors=design$factors))
  if (inherits(design, "bayes_design") && design$type %in% c("rsm", "rsm_pseudo")) return(list(data=design$data, factors=design$roles$factors))
  if (is.matrix(design)) design <- as.data.frame(design)
  if (is.data.frame(design)) {
    if (is.null(factors)) factors <- names(design)[vapply(design, is.numeric, logical(1))]
    return(list(data=design, factors=.baf_validate_columns(design, factors, "factors", allow_null=FALSE)))
  }
  .baf_stop("Expected a bayes_rsm_design, RSM bayes_design, matrix, or data frame.")
}

.baf_rsm_object_basis <- function(design, model="second_order", powers=0.5, region=NULL, grid_n=7L) {
  ob <- .baf_rsm_object_data(design)
  b <- .baf_rsm_basis(ob$data, ob$factors, model=model, powers=powers)
  rp <- .baf_rsm_region_points(ob$factors, region=region, grid_n=grid_n)
  br <- .baf_rsm_basis(rp, ob$factors, model=model, powers=powers)
  list(data=ob$data,factors=ob$factors,X=b$X,term_map=b$term_map,region_points=rp,Xr=br$X,powers=b$powers)
}

.baf_rsm_objective <- function(X, criterion, Xr=NULL) {
  m <- .baf_rsm_information_metrics(X, Xr)
  if (!m$estimable) return(Inf)
  switch(criterion,
    D = -m$logdet,
    A = m$trace,
    I = m$I,
    G = m$G,
    .baf_stop("Unknown optimality criterion."))
}

#' Generate an A-, D-, I-, or G-optimal exact design from a candidate set
#'
#' Uses a deterministic seeded exchange search implemented in base R. This
#' routine is intended for transparent teaching, reproducible candidate-set
#' design, and package validation. Specialist optimal-design packages may be
#' used separately for larger industrial search problems.
#'
#' @param factors Factor names or number of factors.
#' @param n_runs Number of distinct candidate points retained.
#' @param criterion One of D, A, I, or G.
#' @param candidate_levels Candidate levels used to build a full grid.
#' @param model First- or second-order model.
#' @param region Prediction region for I/G criteria.
#' @param iterations Maximum exchange sweeps.
#' @param seed Random seed.
#' @return A `bayes_rsm_design`.
#' @export
#' @noRd
#' @examples
#' # Example 1: D-optimal two-factor quadratic design
#' bayes_optimal_design(c("N", "P"), n_runs = 9, criterion = "D")
#' # Example 2: A-optimal design
#' bayes_optimal_design(2, n_runs = 9, criterion = "A", iterations = 5)
#' # Example 3: I-optimal design for prediction
#' bayes_optimal_design(c("x1", "x2"), 10, criterion = "I", iterations = 5)
bayes_optimal_design <- function(factors, n_runs, criterion = c("D","A","I","G"),
                                 candidate_levels = c(-1,0,1),
                                 model = c("second_order","first_order"),
                                 region = NULL, iterations = 30L,
                                 seed = 20260826) {
  factors <- .baf_rsm_clean_factor_names(factors); k <- length(factors)
  criterion <- match.arg(criterion); model <- match.arg(model)
  cand <- .baf_rsm_expand_grid(as.numeric(candidate_levels), k, factors)
  bc <- .baf_rsm_basis(cand, factors, model=model)
  p <- ncol(bc$X); n_runs <- as.integer(n_runs)
  if (!is.finite(n_runs) || n_runs < p) .baf_stop("'n_runs' must be at least the number of estimable model terms: ", p)
  if (n_runs > nrow(cand)) .baf_stop("'n_runs' cannot exceed the number of distinct candidate points.")
  rp <- if (criterion %in% c("I","G")) .baf_rsm_region_points(factors, region=region, grid_n=7L, seed=seed) else NULL
  Xr <- if (is.null(rp)) NULL else .baf_rsm_basis(rp, factors, model=model)$X
  set.seed(seed)
  best_idx <- NULL; best_obj <- Inf
  for (attempt in seq_len(100L)) {
    idx <- sample(seq_len(nrow(cand)), n_runs)
    obj <- .baf_rsm_objective(bc$X[idx,,drop=FALSE], criterion, Xr)
    if (is.finite(obj) && obj < best_obj) { best_idx <- idx; best_obj <- obj }
  }
  if (is.null(best_idx)) .baf_stop("Could not initialize a full-rank candidate design. Expand the candidate set or increase n_runs.")
  idx <- best_idx; iterations <- as.integer(iterations)
  for (it in seq_len(max(1L, iterations))) {
    improved <- FALSE
    outside <- setdiff(seq_len(nrow(cand)), idx)
    for (pos in seq_along(idx)) {
      current <- idx[pos]; local_best <- best_obj; local_candidate <- current
      for (j in outside) {
        trial <- idx; trial[pos] <- j
        obj <- .baf_rsm_objective(bc$X[trial,,drop=FALSE], criterion, Xr)
        if (is.finite(obj) && obj < local_best - 1e-10) { local_best <- obj; local_candidate <- j }
      }
      if (local_candidate != current) {
        idx[pos] <- local_candidate; best_obj <- local_best; improved <- TRUE
        outside <- setdiff(seq_len(nrow(cand)), idx)
      }
    }
    if (!improved) break
  }
  runs <- cand[idx,,drop=FALSE]; rownames(runs) <- NULL
  runs <- cbind(run_id=seq_len(nrow(runs)), runs, coded_point_type=paste0(tolower(criterion), "_optimal"))
  .baf_new_rsm_design(runs, factors, paste0(tolower(criterion), "_optimal"), seed=seed,
                      metadata=list(criterion=criterion, candidate_levels=candidate_levels, model=model,
                                    objective=best_obj, candidate_size=nrow(cand), exchange_iterations=iterations))
}

#' Import a custom or rsmFlow-like response-surface design
#'
#' The adapter accepts data frames/matrices directly and also attempts to find a
#' data-frame component named `runs`, `design`, `data`, `coded`, or `points` in
#' external objects. This avoids a hard dependency on project-local rsmFlow.
#'
#' @param x Design object, matrix, or data frame.
#' @param factors Numeric design columns. If NULL, numeric columns are used.
#' @param design_name Descriptive design family name.
#' @return A `bayes_rsm_design`.
#' @export
#' @noRd
#' @examples
#' # Example 1: custom factorial matrix
#' bayes_rsm_import(expand.grid(x1=c(-1,0,1), x2=c(-1,0,1)))
#' # Example 2: specify factor columns explicitly
#' bayes_rsm_import(data.frame(N=c(-1,0,1), P=c(1,0,-1), label=letters[1:3]), c("N","P"))
#' # Example 3: an existing bayes RSM design is returned unchanged
#' bayes_rsm_import(bayes_ccd(c("N","P")))
bayes_rsm_import <- function(x, factors = NULL, design_name = "custom") {
  if (inherits(x, "bayes_rsm_design")) return(x)
  d <- NULL
  if (is.data.frame(x) || is.matrix(x)) d <- as.data.frame(x)
  if (is.null(d) && is.list(x)) {
    for (nm in c("runs","design","data","coded","points")) {
      if (!is.null(x[[nm]]) && (is.data.frame(x[[nm]]) || is.matrix(x[[nm]]))) { d <- as.data.frame(x[[nm]]); break }
    }
  }
  if (is.null(d)) {
    d <- tryCatch(as.data.frame(x), error=function(e) NULL)
  }
  if (is.null(d)) .baf_stop("Could not extract a design table from 'x'. Supply a matrix/data frame or an object with a runs/design/data/coded/points component.")
  if (is.null(factors)) {
    candidates <- names(d)[vapply(d, is.numeric, logical(1))]
    candidates <- setdiff(candidates, c("run_id","response","yield"))
    if (!length(candidates)) .baf_stop("No numeric factor columns were detected; supply 'factors'.")
    factors <- candidates
  }
  factors <- .baf_validate_columns(d, factors, "factors", allow_null=FALSE)
  if (is.null(d$run_id)) d$run_id <- seq_len(nrow(d))
  .baf_new_rsm_design(d, factors, design_name, metadata=list(source_class=class(x)))
}

#' Audit estimability, conditioning, orthogonality, and prediction variance
#'
#' @param design RSM design or design data frame.
#' @param model First-order, second-order, or pseudoquadratic basis.
#' @param powers Fractional powers for pseudoquadratic models.
#' @param region Prediction region.
#' @param grid_n Grid resolution per factor.
#' @return A `bayes_rsm_audit` object.
#' @export
#' @noRd
#' @examples
#' # Example 1: audit a CCD
#' bayes_rsm_audit(bayes_ccd(c("x1","x2")))
#' # Example 2: audit a Box-Behnken design
#' bayes_rsm_audit(bayes_box_behnken(3))
#' # Example 3: pseudoquadratic audit on [0,2]
#' bayes_rsm_audit(expand.grid(x1=c(0,1,2), x2=c(0,1,2)), model="pseudoquadratic", powers=0.5, region=list(x1=c(0,2),x2=c(0,2)))
bayes_rsm_audit <- function(design, model = c("second_order","first_order","pseudoquadratic"),
                            powers = 0.5, region = NULL, grid_n = 7L) {
  model <- match.arg(model)
  b <- .baf_rsm_object_basis(design, model=model, powers=powers, region=region, grid_n=grid_n)
  X <- b$X; sv <- svd(X, nu=0, nv=0)$d; rank <- qr(X)$rank; p <- ncol(X)
  estimable <- rank == p
  cond_raw <- if (length(sv) && min(sv) > 0) max(sv)/min(sv) else Inf
  Xs <- X
  if (ncol(Xs) > 1L) {
    zz <- scale(Xs[,-1,drop=FALSE], center=TRUE, scale=TRUE)
    zz[!is.finite(zz)] <- 0
    Xs <- cbind(`(Intercept)`=1, zz)
  }
  svs <- svd(Xs, nu=0, nv=0)$d
  cond_scaled <- if (length(svs) && min(svs) > 0) max(svs)/min(svs) else Inf
  cor_terms <- if (ncol(X) > 2L) suppressWarnings(stats::cor(X[,-1,drop=FALSE])) else matrix(1, nrow=max(1,ncol(X)-1), ncol=max(1,ncol(X)-1))
  if (length(cor_terms)) diag(cor_terms) <- 0
  max_term_cor <- if (length(cor_terms)) max(abs(cor_terms), na.rm=TRUE) else 0
  if (!is.finite(max_term_cor)) max_term_cor <- NA_real_
  vif <- rep(NA_real_, max(0,ncol(X)-1)); names(vif) <- if (ncol(X)>1) colnames(X)[-1] else character()
  if (ncol(X)>2L) {
    C <- suppressWarnings(stats::cor(X[,-1,drop=FALSE]))
    ci <- tryCatch(solve(C), error=function(e) NULL)
    if (!is.null(ci)) vif <- diag(ci)
  }
  m <- .baf_rsm_information_metrics(X, b$Xr)
  pv <- if (m$estimable) rowSums((b$Xr %*% m$inverse) * b$Xr) else rep(Inf, nrow(b$Xr))
  fds <- data.frame(probability=c(.1,.25,.5,.75,.9,.95,1), scaled_prediction_variance=as.numeric(stats::quantile(pv, c(.1,.25,.5,.75,.9,.95,1), na.rm=TRUE)), stringsAsFactors=FALSE)
  rad <- sqrt(rowSums(as.matrix(b$region_points)^2)); rg <- round(rad, 1)
  vdg <- do.call(rbind, lapply(split(seq_along(pv), rg), function(ix) data.frame(radius=mean(rad[ix]), mean=mean(pv[ix]), min=min(pv[ix]), max=max(pv[ix]), n=length(ix))))
  cvs <- vapply(split(seq_along(pv), rg), function(ix) if (length(ix)>=4 && mean(pv[ix])>0) stats::sd(pv[ix])/mean(pv[ix]) else NA_real_, numeric(1))
  rot_score <- 1/(1+mean(cvs, na.rm=TRUE)); if (!is.finite(rot_score)) rot_score <- NA_real_
  failures <- character(); warnings <- character()
  if (!estimable) failures <- c(failures,"not_estimable")
  if (is.finite(cond_scaled) && cond_scaled > 1e6) warnings <- c(warnings,"high_condition_number")
  if (is.finite(max_term_cor) && max_term_cor > .95) warnings <- c(warnings,"strong_term_correlation")
  status <- if (length(failures)) "FAIL" else if (length(warnings)) "WARNING" else "PASS"
  out <- list(status=status, model=model, factors=b$factors, n_runs=nrow(X), n_terms=p,
              rank=rank, estimable=estimable, singular_values=sv,
              condition_number=cond_raw, condition_number_scaled=cond_scaled,
              max_abs_term_correlation=max_term_cor, vif=vif,
              information=list(A=m$A,D=m$D,I=m$I,G=m$G,trace=m$trace,determinant=m$determinant,covariance_determinant=m$covariance_determinant,logdet=m$logdet,covariance_logdet=m$covariance_logdet),
              integrated_prediction_variance=m$I, max_prediction_variance=m$G,
              prediction_variance=pv, fds=fds, vdg=vdg,
              approximate_rotatability_score=rot_score, term_map=b$term_map,
              region_points=b$region_points, failures=failures, warnings=warnings,
              note="Prediction-variance criteria assume homoscedastic unit residual variance; multiply by sigma^2 for response-scale variance.")
  class(out) <- "bayes_rsm_audit"; out
}

#' Compare classical information efficiency for an experimental matrix
#'
#' @param design Candidate design.
#' @param reference Optional reference design.
#' @param model Model basis.
#' @param powers Pseudoquadratic powers.
#' @param region Prediction region.
#' @param grid_n Integration grid resolution.
#' @param style `standard` or the run-adjusted relative-efficiency convention
#'   used by Briones-Encinia and Martinez-Garza (2002).
#' @return A one-row data frame of design criteria and optional relative values.
#' @export
#' @noRd
#' @examples
#' # Example 1: CCD information criteria
#' bayes_design_efficiency(bayes_ccd(c("x1","x2")))
#' # Example 2: compare CCD with a 3-level factorial
#' bayes_design_efficiency(bayes_ccd(c("x1","x2")), expand.grid(x1=c(-1,0,1),x2=c(-1,0,1)))
#' # Example 3: article-style run adjustment
#' bayes_design_efficiency(bayes_ccd(c("x1","x2")), expand.grid(x1=c(-1,0,1),x2=c(-1,0,1)), style="briones2002")
bayes_design_efficiency <- function(design, reference = NULL,
                                    model = c("second_order","first_order","pseudoquadratic"),
                                    powers = 0.5, region = NULL, grid_n = 7L,
                                    style = c("standard","briones2002")) {
  model <- match.arg(model); style <- match.arg(style)
  a <- bayes_rsm_audit(design, model=model, powers=powers, region=region, grid_n=grid_n)
  out <- data.frame(n_runs=a$n_runs, rank=a$rank, n_terms=a$n_terms,
                    A=a$information$A, D=a$information$D,
                    I=a$information$I, G=a$information$G,
                    trace=a$information$trace, determinant=a$information$determinant,
                    covariance_determinant=a$information$covariance_determinant,
                    condition_number_scaled=a$condition_number_scaled,
                    stringsAsFactors=FALSE)
  if (!is.null(reference)) {
    r <- bayes_rsm_audit(reference, model=model, powers=powers, region=region, grid_n=grid_n)
    run_factor <- if (style=="briones2002") r$n_runs/a$n_runs else 1
    out$relative_A <- if (a$information$trace>0) (r$information$trace/a$information$trace)*run_factor else NA_real_
    # Larger information determinant is better. The Briones-Encinia and
    # Martinez-Garza convention is equivalently the ratio of covariance
    # determinants, reference/candidate, followed by the run-count adjustment.
    out$relative_D <- if (a$information$D>0 && r$information$D>0) {
      if (style == "briones2002")
        exp(r$information$covariance_logdet - a$information$covariance_logdet) * run_factor
      else a$information$D / r$information$D
    } else NA_real_
    out$relative_I <- if (a$information$I>0) (r$information$I/a$information$I)*run_factor else NA_real_
    out$relative_G <- if (a$information$G>0) (r$information$G/a$information$G)*run_factor else NA_real_
    attr(out,"reference_n") <- r$n_runs
    attr(out,"relative_efficiency_style") <- style
  }
  out
}

#' Compare several response-surface designs without declaring one universal winner
#'
#' @param designs Named list of designs.
#' @param reference Optional reference design used for relative efficiencies.
#' @param ... Passed to `bayes_design_efficiency`.
#' @return A data frame, one row per candidate design.
#' @export
#' @noRd
#' @examples
#' # Example 1: compare CCD and three-level factorial
#' bayes_compare_designs(list(CCD=bayes_ccd(c("x1","x2")), F3=expand.grid(x1=c(-1,0,1),x2=c(-1,0,1))))
#' # Example 2: compare CCD and an optimal design
#' bayes_compare_designs(list(CCD=bayes_ccd(c("x1","x2")), D=bayes_optimal_design(2,9,"D")))
#' # Example 3: use one common reference
#' bayes_compare_designs(list(CCD=bayes_ccd(c("x1","x2"))), reference=expand.grid(x1=c(-1,0,1),x2=c(-1,0,1)))
bayes_compare_designs <- function(designs, reference = NULL, ...) {
  if (!is.list(designs) || !length(designs)) .baf_stop("'designs' must be a non-empty list.")
  if (is.null(names(designs))) names(designs) <- paste0("design_", seq_along(designs))
  out <- lapply(seq_along(designs), function(i) {
    z <- bayes_design_efficiency(designs[[i]], reference=reference, ...)
    cbind(design=names(designs)[i], z, stringsAsFactors=FALSE)
  })
  ans <- do.call(rbind,out); rownames(ans) <- NULL; ans
}

#' Evaluate how design efficiency changes across regions of interest
#'
#' @param design Candidate design.
#' @param regions Named list whose elements are named factor bounds or point matrices.
#' @param criterion Criterion to return: I, G, trace, A, or D.
#' @param model Model basis.
#' @param powers Pseudoquadratic powers.
#' @param grid_n Integration resolution.
#' @return A data frame of region-specific criteria.
#' @export
#' @noRd
#' @examples
#' # Example 1: full and inner CCD regions
#' bayes_design_region_sensitivity(bayes_ccd(c("x1","x2")), list(full=list(x1=c(-1,1),x2=c(-1,1)), inner=list(x1=c(-.5,.5),x2=c(-.5,.5))))
#' # Example 2: G criterion
#' bayes_design_region_sensitivity(bayes_ccd(c("x1","x2")), list(full=list(x1=c(-1,1),x2=c(-1,1))), criterion="G")
#' # Example 3: second-order D criterion is region invariant but can be reported
#' bayes_design_region_sensitivity(bayes_ccd(c("x1","x2")), list(full=list(x1=c(-1,1),x2=c(-1,1))), criterion="D")
bayes_design_region_sensitivity <- function(design, regions, criterion=c("I","G","trace","A","D"),
                                             model=c("second_order","first_order","pseudoquadratic"), powers=0.5, grid_n=7L) {
  criterion <- match.arg(criterion); model <- match.arg(model)
  if (!is.list(regions) || !length(regions)) .baf_stop("'regions' must be a non-empty list.")
  if (is.null(names(regions))) names(regions) <- paste0("region_",seq_along(regions))
  ans <- lapply(seq_along(regions), function(i) {
    a <- bayes_rsm_audit(design, model=model, powers=powers, region=regions[[i]], grid_n=grid_n)
    val <- switch(criterion,I=a$information$I,G=a$information$G,trace=a$information$trace,A=a$information$A,D=a$information$D)
    data.frame(region=names(regions)[i],criterion=criterion,value=val,n_runs=a$n_runs,stringsAsFactors=FALSE)
  })
  do.call(rbind,ans)
}

.baf_rsm_add_basis_columns <- function(data, factors, model, powers=0.5) {
  b <- .baf_rsm_basis(data, factors, model=model, powers=powers, add_intercept=FALSE)
  out <- data
  for (nm in colnames(b$X)) out[[nm]] <- b$X[,nm]
  list(data=out, term_map=b$term_map, rhs=paste(colnames(b$X),collapse=" + "), powers=b$powers)
}

#' Specify a Bayesian first- or second-order response-surface model
#'
#' @param data Data frame containing observed response and quantitative factors,
#'   or a `bayes_rsm_design` whose run table contains the response.
#' @param response Response column.
#' @param factors Quantitative factor columns. For a `bayes_rsm_design`, defaults
#'   to its declared design factors.
#' @param order Polynomial order 1 or 2.
#' @param family Gaussian or Student-t.
#' @return A `bayes_design` compatible with `bayes_fit`.
#' @export
#' @noRd
#' @examples
#' # Example 1: fit-ready CCD teaching data
#' d <- bayes_teaching_data("ccd"); bayes_rsm(d,"yield",c("coded_N","coded_P"))
#' # Example 2: first-order surface
#' bayes_rsm(d,"yield",c("coded_N","coded_P"),order=1)
#' # Example 3: inspect routing
#' bayes_plan(bayes_rsm(d,"yield",c("coded_N","coded_P")))
bayes_rsm <- function(data, response, factors = NULL, order = 2L,
                      family = c("gaussian","student")) {
  family <- match.arg(family); order <- as.integer(order)
  if (!order %in% c(1L,2L)) .baf_stop("'order' must be 1 or 2.")
  if (inherits(data,"bayes_rsm_design")) {
    if (is.null(factors)) factors <- data$factors
    data <- data$runs
  }
  if (!is.data.frame(data)) .baf_stop("'data' must be a data frame or bayes_rsm_design.")
  response <- .baf_resolve_name(data,response,"response")
  factors <- .baf_validate_columns(data,factors,"factors",allow_null=FALSE)
  if (any(!vapply(data[factors],is.numeric,logical(1)))) .baf_stop("RSM factors must be numeric.")
  .baf_validate_family_response(data,response,family)
  model <- if (order==1L) "first_order" else "second_order"
  z <- .baf_rsm_add_basis_columns(data,factors,model)
  d <- .baf_new_design05(z$data,"rsm",response,family,
                         roles=list(factors=factors,fixed=colnames(.baf_rsm_basis(data,factors,model,add_intercept=FALSE)$X)),
                         model_options=list(fixed_rhs=z$rhs,rsm_model=model,rsm_order=order,rsm_term_map=z$term_map,rsm_factors=factors))
  d$version <- "1.1.0"; d$design_label <- "Bayesian response-surface model"; d
}

#' Specify a pseudoquadratic Bayesian response surface
#'
#' The implementation uses the identifiable transformed-quadratic definition
#' `z_j = x_j^a_j`, then fits linear, pure quadratic, and pairwise interaction
#' terms in z. The 2002 source article prints the pure quadratic exponent in a
#' way that appears identical to the linear exponent; using that literal print
#' would duplicate columns and be non-identifiable, so this function records
#' the transformed-quadratic interpretation explicitly.
#'
#' @param data Data frame.
#' @param response Response column.
#' @param factors Non-negative quantitative factors, commonly coded on [0,2].
#' @param powers One exponent or one exponent per factor.
#' @param family Gaussian or Student-t.
#' @return A `bayes_design`.
#' @export
#' @noRd
#' @examples
#' # Example 1: square-root pseudoquadratic fertilizer model
#' d <- bayes_teaching_data("pseudoquadratic"); bayes_pseudoquadratic(d,"yield",c("N_code","P_code"),.5)
#' # Example 2: different factor powers
#' bayes_pseudoquadratic(d,"yield",c("N_code","P_code"),c(.6,.8))
#' # Example 3: inspect the native Bayesian plan
#' bayes_plan(bayes_pseudoquadratic(d,"yield",c("N_code","P_code"),.5))
bayes_pseudoquadratic <- function(data, response, factors, powers=0.5,
                                  family=c("gaussian","student")) {
  family <- match.arg(family)
  if (!is.data.frame(data)) .baf_stop("'data' must be a data frame.")
  response <- .baf_resolve_name(data,response,"response")
  factors <- .baf_validate_columns(data,factors,"factors",allow_null=FALSE)
  .baf_validate_family_response(data,response,family)
  z <- .baf_rsm_add_basis_columns(data,factors,"pseudoquadratic",powers)
  d <- .baf_new_design05(z$data,"rsm_pseudo",response,family,
                         roles=list(factors=factors,fixed=colnames(.baf_rsm_basis(data,factors,"pseudoquadratic",powers,add_intercept=FALSE)$X)),
                         model_options=list(fixed_rhs=z$rhs,rsm_model="pseudoquadratic",rsm_order=2L,rsm_term_map=z$term_map,rsm_factors=factors,rsm_powers=z$powers,
                                            source_note="Transformed-quadratic interpretation z=x^a, z^2=x^(2a); see package vignette for the apparent exponent duplication in the printed 2002 equation."))
  d$version <- "1.1.0"; d$design_label <- "Bayesian pseudoquadratic response-surface model"; d
}

.baf_rsm_prepare_newdata <- function(design, newdata) {
  if (!design$type %in% c("rsm","rsm_pseudo")) return(newdata)
  factors <- design$model_options$rsm_factors
  miss <- setdiff(factors,names(newdata)); if (length(miss)) .baf_stop("Prediction data are missing RSM factor(s): ",paste(miss,collapse=", "))
  model <- design$model_options$rsm_model
  powers <- design$model_options$rsm_powers %||% 0.5
  .baf_rsm_add_basis_columns(newdata,factors,model,powers)$data
}

.baf_rsm_draw_coefficients <- function(fit) {
  if (!inherits(fit,"bayes_fit") || !fit$design$type %in% c("rsm","rsm_pseudo")) .baf_stop("'fit' must be an RSM bayes_fit.")
  dr <- .baf_parameter_draws(fit)
  tm <- fit$design$model_options$rsm_term_map
  wanted <- c("(Intercept)",tm$column)
  out <- matrix(NA_real_,nrow=nrow(dr),ncol=length(wanted),dimnames=list(NULL,wanted))
  for (nm in wanted) {
    candidates <- c(nm,paste0("b_",nm),gsub("[()]","",paste0("b_",nm)))
    hit <- intersect(candidates,colnames(dr))
    if (!length(hit) && nm=="(Intercept)") hit <- intersect(c("Intercept","b_Intercept"),colnames(dr))
    if (!length(hit)) .baf_stop("Could not locate posterior coefficient for RSM term: ",nm)
    out[,nm] <- dr[,hit[1]]
  }
  out
}

.baf_rsm_beta_geometry <- function(beta, term_map, factors) {
  k <- length(factors); b <- setNames(rep(0,k),factors); B <- matrix(0,k,k,dimnames=list(factors,factors))
  for (i in seq_len(nrow(term_map))) {
    tr <- term_map[i,]
    val <- beta[tr$column]
    if (tr$kind %in% c("linear","linear_transformed")) b[tr$factor1] <- val
    if (tr$kind %in% c("pure_quadratic","pure_quadratic_transformed")) B[tr$factor1,tr$factor1] <- val
    if (tr$kind %in% c("interaction","interaction_transformed")) {
      B[tr$factor1,tr$factor2] <- val/2; B[tr$factor2,tr$factor1] <- val/2
    }
  }
  list(b=b,B=B)
}

#' Posterior canonical analysis for a fitted response surface
#'
#' @param fit RSM `bayes_fit`.
#' @param level Credible interval mass.
#' @param tolerance Eigenvalue tolerance used to flag nearly flat directions.
#' @param max_draws Maximum posterior draws used for geometry.
#' @return A `bayes_rsm_canonical` object containing draw-level stationary points and classifications.
#' @export
#' @noRd
#' @examples
#' # Example 1: native teaching fit
#' f <- bayes_fit(bayes_rsm(bayes_teaching_data("ccd"),"yield",c("coded_N","coded_P")),draws=300); bayes_rsm_canonical(f)
#' # Example 2: 90 percent intervals
#' bayes_rsm_canonical(f,level=.90)
#' # Example 3: stricter flat-direction tolerance
#' bayes_rsm_canonical(f,tolerance=1e-5)
bayes_rsm_canonical <- function(fit, level=.95, tolerance=1e-8, max_draws=1000L) {
  if (!inherits(fit,"bayes_fit") || !fit$design$type %in% c("rsm","rsm_pseudo")) .baf_stop("'fit' must be a fitted response-surface model.")
  if (fit$design$model_options$rsm_order != 2L) .baf_stop("Canonical analysis requires a second-order response surface.")
  Bdraw <- .baf_rsm_draw_coefficients(fit); if (nrow(Bdraw)>max_draws) Bdraw <- Bdraw[seq_len(max_draws),,drop=FALSE]
  factors <- fit$design$model_options$rsm_factors; tm <- fit$design$model_options$rsm_term_map; k <- length(factors)
  stationary <- matrix(NA_real_,nrow(Bdraw),k,dimnames=list(NULL,factors)); eig <- matrix(NA_real_,nrow(Bdraw),k); cls <- character(nrow(Bdraw))
  for (i in seq_len(nrow(Bdraw))) {
    g <- .baf_rsm_beta_geometry(Bdraw[i,],tm,factors)
    ev <- eigen((g$B+t(g$B))/2,symmetric=TRUE,only.values=TRUE)$values; eig[i,] <- ev
    stationary[i,] <- tryCatch(as.vector(-0.5*solve(g$B,g$b)),error=function(e) rep(NA_real_,k))
    cls[i] <- if (all(ev < -tolerance)) "maximum" else if (all(ev > tolerance)) "minimum" else if (any(ev < -tolerance) && any(ev > tolerance)) "saddle" else "ridge_or_flat"
  }
  alpha <- (1-level)/2
  ss <- do.call(rbind,lapply(seq_along(factors),function(j){x<-stationary[,j];q<-stats::quantile(x,c(alpha,.5,1-alpha),na.rm=TRUE,names=FALSE);data.frame(factor=factors[j],mean=mean(x,na.rm=TRUE),median=q[2],lower=q[1],upper=q[3])}))
  out <- list(summary=ss,stationary_draws=stationary,eigenvalue_draws=eig,
              classification=prop.table(table(factor(cls,levels=c("maximum","minimum","saddle","ridge_or_flat")))),level=level,
              transformed_space=fit$design$type=="rsm_pseudo",powers=fit$design$model_options$rsm_powers %||% NULL,
              note=if(fit$design$type=="rsm_pseudo") "Canonical geometry is computed in transformed z=x^a coordinates." else "Canonical geometry is computed in the fitted coded-factor coordinates.")
  class(out)<-"bayes_rsm_canonical"; out
}

.baf_rsm_basis_vector <- function(point, factors, model, powers=0.5) {
  d <- as.data.frame(as.list(setNames(as.numeric(point),factors)))
  as.numeric(.baf_rsm_basis(d,factors,model=model,powers=powers)$X[1,])
}

.baf_rsm_prediction_from_beta <- function(beta, point, factors, model, powers=0.5) sum(beta*.baf_rsm_basis_vector(point,factors,model,powers))

.baf_rsm_validate_bounds <- function(bounds, factors, data=NULL) {
  if (is.null(bounds)) {
    if (is.null(data)) return(setNames(rep(list(c(-1,1)),length(factors)),factors))
    return(setNames(lapply(factors,function(f) range(data[[f]],na.rm=TRUE)),factors))
  }
  if (!is.list(bounds) || is.null(names(bounds))) .baf_stop("'bounds' must be a named list.")
  miss <- setdiff(factors,names(bounds)); if (length(miss)) .baf_stop("Bounds are missing: ",paste(miss,collapse=", "))
  out <- lapply(factors,function(f){b<-as.numeric(bounds[[f]]);if(length(b)!=2L||any(!is.finite(b))||b[1]>=b[2]) .baf_stop("Invalid bounds for ",f);b});names(out)<-factors;out
}

#' Posterior bounded optimum for a multivariable response surface
#'
#' @param fit Fitted RSM model.
#' @param bounds Named low/high bounds for each factor.
#' @param goal Maximize or minimize the response.
#' @param max_draws Maximum posterior draws optimized.
#' @param level Credible interval mass.
#' @param start Optional starting point; defaults to the bound midpoints.
#' @return A `bayes_rsm_optimum` object.
#' @export
#' @noRd
#' @examples
#' # Example 1: posterior biological maximum
#' f <- bayes_fit(bayes_rsm(bayes_teaching_data("ccd"),"yield",c("coded_N","coded_P")),draws=250); bayes_rsm_optimum(f,list(coded_N=c(-1.5,1.5),coded_P=c(-1.5,1.5)),max_draws=100)
#' # Example 2: minimum instead of maximum
#' bayes_rsm_optimum(f,list(coded_N=c(-1,1),coded_P=c(-1,1)),goal="min",max_draws=20)
#' # Example 3: 90 percent intervals
#' bayes_rsm_optimum(f,list(coded_N=c(-1,1),coded_P=c(-1,1)),level=.90,max_draws=20)
bayes_rsm_optimum <- function(fit, bounds, goal=c("max","min"), max_draws=500L, level=.95, start=NULL) {
  goal <- match.arg(goal)
  if (!is.finite(level) || level <= 0 || level >= 1) .baf_stop("'level' must lie between 0 and 1.")
  max_draws <- as.integer(max_draws); if (!is.finite(max_draws) || max_draws < 2L) .baf_stop("'max_draws' must be at least 2.")
  if (!inherits(fit,"bayes_fit") || !fit$design$type %in% c("rsm","rsm_pseudo")) .baf_stop("'fit' must be an RSM bayes_fit.")
  factors <- fit$design$model_options$rsm_factors; bounds <- .baf_rsm_validate_bounds(bounds,factors,fit$design$data)
  lo <- vapply(bounds,`[`,numeric(1),1); hi <- vapply(bounds,`[`,numeric(1),2); if(is.null(start)) start <- (lo+hi)/2
  beta <- .baf_rsm_draw_coefficients(fit); if(nrow(beta)>max_draws) beta<-beta[seq_len(max_draws),,drop=FALSE]
  model<-fit$design$model_options$rsm_model;powers<-fit$design$model_options$rsm_powers%||%.5
  pts<-matrix(NA_real_,nrow(beta),length(factors),dimnames=list(NULL,factors));val<-rep(NA_real_,nrow(beta));boundary<-logical(nrow(beta))
  sg <- if(goal=="max") -1 else 1
  for(i in seq_len(nrow(beta))){
    fn<-function(x) sg*.baf_rsm_prediction_from_beta(beta[i,],x,factors,model,powers)
    op<-tryCatch(stats::optim(start,fn,method="L-BFGS-B",lower=lo,upper=hi),error=function(e)NULL)
    if(!is.null(op)){pts[i,]<-op$par;val[i]<-.baf_rsm_prediction_from_beta(beta[i,],op$par,factors,model,powers);boundary[i]<-any(abs(op$par-lo)<1e-5|abs(op$par-hi)<1e-5)}
  }
  alpha<-(1-level)/2; sm<-do.call(rbind,lapply(seq_along(factors),function(j){x<-pts[,j];q<-stats::quantile(x,c(alpha,.5,1-alpha),na.rm=TRUE,names=FALSE);data.frame(quantity=factors[j],mean=mean(x,na.rm=TRUE),median=q[2],lower=q[1],upper=q[3])}))
  qv<-stats::quantile(val,c(alpha,.5,1-alpha),na.rm=TRUE,names=FALSE);sm<-rbind(sm,data.frame(quantity="response",mean=mean(val,na.rm=TRUE),median=qv[2],lower=qv[1],upper=qv[3]))
  out<-list(summary=sm,optimum_draws=pts,response_draws=val,boundary_probability=mean(boundary,na.rm=TRUE),goal=goal,bounds=bounds,level=level)
  class(out)<-"bayes_rsm_optimum";out
}

#' Posterior economic optimum for a response surface
#'
#' @param fit Fitted RSM model.
#' @param bounds Factor bounds.
#' @param output_price Price per response unit.
#' @param input_costs Named cost per unit of each factor.
#' @param fixed_cost Constant cost.
#' @param max_draws Posterior draws optimized.
#' @param level Credible interval mass.
#' @return A `bayes_rsm_optimum` with profit draws.
#' @export
#' @noRd
#' @examples
#' # Example 1: simple economic optimum
#' f <- bayes_fit(bayes_rsm(bayes_teaching_data("ccd"),"yield",c("N","P")),draws=200); bayes_rsm_economic_optimum(f,list(N=c(40,200),P=c(20,100)),1200,c(N=5,P=4),max_draws=20)
#' # Example 2: include fixed cost
#' bayes_rsm_economic_optimum(f,list(N=c(40,200),P=c(20,100)),1200,c(N=5,P=4),fixed_cost=300,max_draws=30)
#' # Example 3: custom interval mass
#' bayes_rsm_economic_optimum(f,list(N=c(40,200),P=c(20,100)),1200,c(N=5,P=4),level=.90,max_draws=30)
bayes_rsm_economic_optimum <- function(fit,bounds,output_price,input_costs,fixed_cost=0,max_draws=500L,level=.95){
  if (!inherits(fit,"bayes_fit") || !fit$design$type %in% c("rsm","rsm_pseudo")) .baf_stop("'fit' must be an RSM bayes_fit.")
  if (!is.finite(level) || level <= 0 || level >= 1) .baf_stop("'level' must lie between 0 and 1.")
  max_draws <- as.integer(max_draws); if (!is.finite(max_draws) || max_draws < 2L) .baf_stop("'max_draws' must be at least 2.")
  if(!is.finite(output_price)||output_price<=0) .baf_stop("'output_price' must be positive.")
  factors<-fit$design$model_options$rsm_factors; bounds<-.baf_rsm_validate_bounds(bounds,factors,fit$design$data)
  if(is.null(names(input_costs))||any(!factors%in%names(input_costs))) .baf_stop("'input_costs' must be named for all RSM factors.")
  costs<-as.numeric(input_costs[factors]);if(any(!is.finite(costs))||any(costs<0)) .baf_stop("Input costs must be finite and non-negative.")
  lo<-vapply(bounds,`[`,numeric(1),1);hi<-vapply(bounds,`[`,numeric(1),2);start<-(lo+hi)/2
  beta<-.baf_rsm_draw_coefficients(fit);if(nrow(beta)>max_draws)beta<-beta[seq_len(max_draws),,drop=FALSE]
  model<-fit$design$model_options$rsm_model;powers<-fit$design$model_options$rsm_powers%||%.5
  pts<-matrix(NA_real_,nrow(beta),length(factors),dimnames=list(NULL,factors));profit<-response<-rep(NA_real_,nrow(beta));boundary<-logical(nrow(beta))
  for(i in seq_len(nrow(beta))){fn<-function(x){pred<-.baf_rsm_prediction_from_beta(beta[i,],x,factors,model,powers);-(output_price*pred-sum(costs*x)-fixed_cost)};op<-tryCatch(stats::optim(start,fn,method="L-BFGS-B",lower=lo,upper=hi),error=function(e)NULL);if(!is.null(op)){pts[i,]<-op$par;response[i]<-.baf_rsm_prediction_from_beta(beta[i,],op$par,factors,model,powers);profit[i]<--op$value;boundary[i]<-any(abs(op$par-lo)<1e-5|abs(op$par-hi)<1e-5)}}
  alpha<-(1-level)/2;sm<-do.call(rbind,lapply(seq_along(factors),function(j){x<-pts[,j];q<-stats::quantile(x,c(alpha,.5,1-alpha),na.rm=TRUE,names=FALSE);data.frame(quantity=factors[j],mean=mean(x,na.rm=TRUE),median=q[2],lower=q[1],upper=q[3])}));qp<-stats::quantile(profit,c(alpha,.5,1-alpha),na.rm=TRUE,names=FALSE);sm<-rbind(sm,data.frame(quantity="profit",mean=mean(profit,na.rm=TRUE),median=qp[2],lower=qp[1],upper=qp[3]))
  out<-list(summary=sm,optimum_draws=pts,response_draws=response,profit_draws=profit,boundary_probability=mean(boundary,na.rm=TRUE),goal="economic_max",bounds=bounds,output_price=output_price,input_costs=setNames(costs,factors),fixed_cost=fixed_cost,level=level);class(out)<-"bayes_rsm_optimum";out
}

#' Posterior steepest-ascent or descent path
#'
#' @param fit Fitted first- or second-order RSM.
#' @param direction Ascent or descent.
#' @param start Starting point, default zero.
#' @param step Step distance.
#' @param n_steps Number of path steps.
#' @param level Credible interval mass.
#' @return A data frame containing the median-gradient path and posterior response intervals.
#' @export
#' @noRd
#' @examples
#' # Example 1: ascent path
#' f <- bayes_fit(bayes_rsm(bayes_teaching_data("ccd"),"yield",c("coded_N","coded_P")),draws=200); bayes_rsm_steepest(f)
#' # Example 2: descent path
#' bayes_rsm_steepest(f,direction="descent")
#' # Example 3: shorter step sequence
#' bayes_rsm_steepest(f,step=.1,n_steps=5)
bayes_rsm_steepest <- function(fit,direction=c("ascent","descent"),start=NULL,step=.25,n_steps=10L,level=.95){
  direction<-match.arg(direction);if(!inherits(fit,"bayes_fit")||!fit$design$type%in%c("rsm","rsm_pseudo")) .baf_stop("'fit' must be an RSM fit.")
  factors<-fit$design$model_options$rsm_factors;k<-length(factors);if(is.null(start))start<-rep(0,k)
  beta<-.baf_rsm_draw_coefficients(fit);tm<-fit$design$model_options$rsm_term_map;med<-apply(beta,2,stats::median);g<-.baf_rsm_beta_geometry(med,tm,factors);grad<-g$b+2*g$B%*%start;grad<-as.numeric(grad);if(direction=="descent")grad<--grad;if(sqrt(sum(grad^2))<1e-12).baf_stop("Local gradient is approximately zero at the starting point.")
  u<-grad/sqrt(sum(grad^2));pts<-t(vapply(0:as.integer(n_steps),function(i)start+i*step*u,numeric(k)));colnames(pts)<-factors
  model<-fit$design$model_options$rsm_model;powers<-fit$design$model_options$rsm_powers%||%.5;alpha<-(1-level)/2
  ans<-lapply(seq_len(nrow(pts)),function(i){pred<-apply(beta,1,function(b).baf_rsm_prediction_from_beta(b,pts[i,],factors,model,powers));q<-stats::quantile(pred,c(alpha,.5,1-alpha),names=FALSE);c(step=i-1,pts[i,],mean=mean(pred),median=q[2],lower=q[1],upper=q[3])});as.data.frame(do.call(rbind,ans))
}

#' Posterior ridge search over fixed-radius shells
#'
#' @param fit Fitted RSM.
#' @param radii Radii from the origin in coded space.
#' @param goal Maximize or minimize.
#' @param directions Number of deterministic random directions sampled per radius.
#' @param seed Random seed.
#' @param level Credible interval mass.
#' @return A data frame containing ridge points and posterior response intervals.
#' @export
#' @noRd
#' @examples
#' # Example 1: ridge maximum path
#' f <- bayes_fit(bayes_rsm(bayes_teaching_data("ccd"),"yield",c("coded_N","coded_P")),draws=150); bayes_rsm_ridge(f,radii=seq(0,.8,.2),directions=200)
#' # Example 2: ridge minima
#' bayes_rsm_ridge(f,radii=c(.2,.5),goal="min",directions=100)
#' # Example 3: reproducible alternative seed
#' bayes_rsm_ridge(f,radii=c(.2,.5),directions=100,seed=99)
bayes_rsm_ridge <- function(fit,radii=seq(0,1.5,length.out=8),goal=c("max","min"),directions=1000L,seed=20260826,level=.95){
  goal<-match.arg(goal);factors<-fit$design$model_options$rsm_factors;k<-length(factors);beta<-.baf_rsm_draw_coefficients(fit);med<-apply(beta,2,stats::median);model<-fit$design$model_options$rsm_model;powers<-fit$design$model_options$rsm_powers%||%.5;set.seed(seed);U<-matrix(stats::rnorm(as.integer(directions)*k),ncol=k);U<-U/sqrt(rowSums(U^2));alpha<-(1-level)/2
  out<-lapply(radii,function(r){if(r==0)pts<-matrix(0,nrow=1,ncol=k) else pts<-U*r;predm<-apply(pts,1,function(x).baf_rsm_prediction_from_beta(med,x,factors,model,powers));j<-if(goal=="max")which.max(predm)else which.min(predm);pt<-pts[j,];pd<-apply(beta,1,function(b).baf_rsm_prediction_from_beta(b,pt,factors,model,powers));q<-stats::quantile(pd,c(alpha,.5,1-alpha),names=FALSE);c(radius=r,pt,mean=mean(pd),median=q[2],lower=q[1],upper=q[3])});ans<-as.data.frame(do.call(rbind,out));names(ans)[2:(k+1)]<-factors;ans
}

#' Prior-informed Bayesian design information criteria
#'
#' @param design Experimental design.
#' @param model RSM model basis.
#' @param powers Pseudoquadratic powers.
#' @param region Prediction region.
#' @param prior_sd Prior standard deviation for coefficients, scalar or vector.
#' @param sigma Assumed residual SD for pre-experimental planning.
#' @param grid_n Region integration resolution.
#' @return A data frame with posterior-covariance A/D/I/G criteria.
#' @export
#' @noRd
#' @examples
#' # Example 1: Bayesian information for a CCD
#' bayes_design_information(bayes_ccd(c("x1","x2")))
#' # Example 2: tighter prior
#' bayes_design_information(bayes_ccd(c("x1","x2")),prior_sd=1)
#' # Example 3: compare assumed residual noise
#' bayes_design_information(bayes_ccd(c("x1","x2")),sigma=2)
bayes_design_information <- function(design,model=c("second_order","first_order","pseudoquadratic"),powers=.5,region=NULL,prior_sd=2.5,sigma=1,grid_n=7L){
  model<-match.arg(model);if(!is.finite(sigma)||sigma<=0).baf_stop("'sigma' must be positive.");b<-.baf_rsm_object_basis(design,model,powers,region,grid_n);p<-ncol(b$X);if(length(prior_sd)==1L)prior_sd<-rep(prior_sd,p);if(length(prior_sd)!=p||any(!is.finite(prior_sd))||any(prior_sd<=0)).baf_stop("'prior_sd' must be one positive value or one per model term.")
  P0<-diag(1/prior_sd^2,p);V<-solve(P0+crossprod(b$X)/sigma^2);pv<-rowSums((b$Xr%*%V)*b$Xr);ld<-determinant(V,logarithm=TRUE);data.frame(n_runs=nrow(b$X),n_terms=p,posterior_trace=sum(diag(V)),posterior_logdet=as.numeric(ld$modulus),bayesian_A=p/sum(diag(V)),bayesian_D=exp(-as.numeric(ld$modulus)/p),bayesian_I=mean(pv),bayesian_G=max(pv),stringsAsFactors=FALSE)
}

#' Simulate pre-experimental Bayesian assurance for an RSM design
#'
#' @param design Experimental design.
#' @param model First/second-order or pseudoquadratic model.
#' @param powers Pseudoquadratic powers.
#' @param region Planning region.
#' @param prior_sd Coefficient prior SD.
#' @param sigma Assumed residual SD.
#' @param n_sim Number of simulated future experiments.
#' @param target Precision, curvature, or interior optimum.
#' @param precision_threshold Posterior-SD threshold used for precision assurance.
#' @param curvature_threshold Minimum absolute canonical eigenvalue regarded as practically curved.
#' @param curvature_probability Posterior probability required to meet the curvature target.
#' @param interior_probability Posterior probability required for the stationary point to lie inside the planning region.
#' @param posterior_draws Posterior coefficient draws used inside each simulated future experiment.
#' @param seed Seed.
#' @return A list with assurance probability and simulation records.
#' @export
#' @noRd
#' @examples
#' # Example 1: precision assurance
#' bayes_rsm_assurance(bayes_ccd(c("x1","x2")),n_sim=20,target="precision")
#' # Example 2: curvature assurance
#' bayes_rsm_assurance(bayes_ccd(c("x1","x2")),n_sim=20,target="curvature")
#' # Example 3: interior-optimum assurance
#' bayes_rsm_assurance(bayes_ccd(c("x1","x2")),n_sim=20,target="interior_optimum")
bayes_rsm_assurance <- function(design,model=c("second_order","first_order","pseudoquadratic"),powers=.5,region=NULL,prior_sd=2.5,sigma=1,n_sim=200L,target=c("precision","curvature","interior_optimum"),precision_threshold=.5,curvature_threshold=.1,curvature_probability=.95,interior_probability=.80,posterior_draws=200L,seed=20260826){
  model<-match.arg(model);target<-match.arg(target)
  n_sim <- as.integer(n_sim); if (!is.finite(n_sim) || n_sim < 2L) .baf_stop("'n_sim' must be at least 2.")
  if (!is.finite(sigma) || sigma <= 0) .baf_stop("'sigma' must be positive.")
  if (!is.finite(precision_threshold) || precision_threshold <= 0) .baf_stop("'precision_threshold' must be positive.")
  if (!is.finite(curvature_threshold) || curvature_threshold < 0) .baf_stop("'curvature_threshold' must be non-negative.")
  if (!is.finite(curvature_probability) || curvature_probability <= 0 || curvature_probability >= 1) .baf_stop("'curvature_probability' must lie between 0 and 1.")
  if (!is.finite(interior_probability) || interior_probability <= 0 || interior_probability >= 1) .baf_stop("'interior_probability' must lie between 0 and 1.")
  posterior_draws <- as.integer(posterior_draws); if (!is.finite(posterior_draws) || posterior_draws < 20L) .baf_stop("'posterior_draws' must be at least 20.")
  b<-.baf_rsm_object_basis(design,model,powers,region,grid_n=5L);p<-ncol(b$X);if(length(prior_sd)==1L)prior_sd<-rep(prior_sd,p);if(length(prior_sd)!=p).baf_stop("'prior_sd' length mismatch.");if(target%in%c("curvature","interior_optimum")&&model=="first_order").baf_stop("Curvature and optimum assurance require a second-order basis.")
  V<-solve(diag(1/prior_sd^2,p)+crossprod(b$X)/sigma^2);sdpost<-sqrt(diag(V));set.seed(seed);n_sim<-as.integer(n_sim);rec<-data.frame(sim=seq_len(n_sim),success=FALSE,metric=NA_real_)
  region_bounds<-lapply(b$factors,function(f)range(b$region_points[[f]],na.rm=TRUE));names(region_bounds)<-b$factors
  for(s in seq_len(n_sim)){beta_true<-stats::rnorm(p,0,prior_sd);y<-as.vector(b$X%*%beta_true+stats::rnorm(nrow(b$X),0,sigma));mn<-as.vector(V%*%(crossprod(b$X,y)/sigma^2));names(mn)<-colnames(b$X)
    if(target=="precision"){rec$metric[s]<-max(sdpost);rec$success[s]<-rec$metric[s]<=precision_threshold}
    else {
      bd <- .baf_draw_mvn(posterior_draws, mn, V)
      colnames(bd) <- colnames(b$X)
      if(target=="curvature") {
        curved <- vapply(seq_len(nrow(bd)), function(ii) {
          gg <- .baf_rsm_beta_geometry(bd[ii,], b$term_map, b$factors)
          ev <- eigen((gg$B+t(gg$B))/2, symmetric=TRUE, only.values=TRUE)$values
          any(abs(ev) >= curvature_threshold)
        }, logical(1))
        rec$metric[s] <- mean(curved)
        rec$success[s] <- rec$metric[s] >= curvature_probability
      } else {
        inside <- vapply(seq_len(nrow(bd)), function(ii) {
          gg <- .baf_rsm_beta_geometry(bd[ii,], b$term_map, b$factors)
          pt <- tryCatch(as.vector(-.5*solve(gg$B,gg$b)), error=function(e) rep(NA_real_,length(b$factors)))
          all(vapply(seq_along(pt), function(j) is.finite(pt[j]) && pt[j]>=region_bounds[[j]][1] && pt[j]<=region_bounds[[j]][2], logical(1)))
        }, logical(1))
        rec$metric[s] <- mean(inside)
        rec$success[s] <- rec$metric[s] >= interior_probability
      }
    }
  }
  list(target=target,assurance=mean(rec$success),records=rec,posterior_sd=sdpost,
       assumptions=list(prior_sd=prior_sd,sigma=sigma,model=model,powers=powers,region=region,
                        precision_threshold=precision_threshold,curvature_threshold=curvature_threshold,
                        curvature_probability=curvature_probability,interior_probability=interior_probability,
                        posterior_draws=posterior_draws),
       note="Assurance is simulation-based under the declared prior, noise, practical-curvature, and probability thresholds; it is not a guarantee of future evidence.")
}

#' Sequentially augment an RSM design using information criteria
#'
#' @param design Existing RSM design.
#' @param n_add Number of new runs.
#' @param criterion D, A, I, G, or Bayesian I.
#' @param candidate_levels Candidate grid levels when no explicit candidate set is supplied.
#' @param candidates Optional candidate data frame.
#' @param model Model basis.
#' @param powers Pseudoquadratic powers.
#' @param region Prediction region.
#' @param prior_sd Prior SD for Bayesian I.
#' @param sigma Planning residual SD.
#' @param seed Seed.
#' @return A new `bayes_rsm_design` with augmentation metadata.
#' @export
#' @noRd
#' @examples
#' # Example 1: add two D-efficient runs
#' bayes_rsm_augment(bayes_ccd(c("x1","x2")),n_add=2,criterion="D")
#' # Example 2: target integrated prediction variance
#' bayes_rsm_augment(bayes_ccd(c("x1","x2")),n_add=1,criterion="I")
#' # Example 3: prior-informed augmentation
#' bayes_rsm_augment(bayes_ccd(c("x1","x2")),n_add=1,criterion="BayesI",prior_sd=1)
bayes_rsm_augment <- function(design,n_add=1L,criterion=c("D","A","I","G","BayesI"),candidate_levels=c(-1.5,-1,0,1,1.5),candidates=NULL,model=c("second_order","first_order","pseudoquadratic"),powers=.5,region=NULL,prior_sd=2.5,sigma=1,seed=20260826){
  criterion<-match.arg(criterion);model<-match.arg(model)
  n_add<-as.integer(n_add); if (!is.finite(n_add) || n_add < 1L) .baf_stop("'n_add' must be at least 1.")
  if (!is.finite(sigma) || sigma <= 0) .baf_stop("'sigma' must be positive.")
  ob<-.baf_rsm_object_data(design);factors<-ob$factors;current<-ob$data[factors];if(is.null(candidates))candidates<-.baf_rsm_expand_grid(candidate_levels,length(factors),factors) else candidates<-as.data.frame(candidates)[factors]
  if (nrow(candidates) < n_add) .baf_stop("The candidate set contains fewer points than 'n_add'.")
  rp<-.baf_rsm_region_points(factors,region,grid_n=7L,seed=seed);Xr<-.baf_rsm_basis(rp,factors,model,powers)$X
  added<-list();for(step in seq_len(n_add)){best<-Inf;bestj<-NA_integer_;for(j in seq_len(nrow(candidates))){trial<-rbind(current,candidates[j,,drop=FALSE]);X<-.baf_rsm_basis(trial,factors,model,powers)$X;if(criterion=="BayesI"){p<-ncol(X);ps<-if(length(prior_sd)==1L)rep(prior_sd,p)else prior_sd;V<-tryCatch(solve(diag(1/ps^2,p)+crossprod(X)/sigma^2),error=function(e)NULL);obj<-if(is.null(V))Inf else mean(rowSums((Xr%*%V)*Xr))}else obj<-.baf_rsm_objective(X,criterion,Xr);if(is.finite(obj)&&obj<best){best<-obj;bestj<-j}}
    if(is.na(bestj)).baf_stop("No valid augmentation point could be selected.");current<-rbind(current,candidates[bestj,,drop=FALSE]);added[[step]]<-candidates[bestj,,drop=FALSE];candidates<-candidates[-bestj,,drop=FALSE]
  }
  runs<-current;runs$run_id<-seq_len(nrow(runs));runs$augmentation_status<-c(rep("existing",nrow(runs)-n_add),rep("added",n_add));.baf_new_rsm_design(runs,factors,paste0("augmented_",if(inherits(design,"bayes_rsm_design"))design$design_type else "custom"),seed=seed,metadata=list(parent=if(inherits(design,"bayes_rsm_design"))design$design_type else class(design),criterion=criterion,n_add=n_add,selected=do.call(rbind,added),objective=best))
}


#' Rank candidate experimental designs across multiple information criteria
#'
#' Ranks each design separately for A-, D-, I-, and G-efficiency. No single
#' universal winner is declared because different criteria answer different
#' precision questions and can disagree substantially.
#'
#' @param designs Named list of candidate designs.
#' @param model Model basis.
#' @param powers Pseudoquadratic powers.
#' @param region Prediction region.
#' @param grid_n Integration grid resolution.
#' @return A data frame containing criteria and criterion-specific ranks.
#' @export
#' @noRd
#' @examples
#' # Example 1: rank a CCD and a three-level factorial
#' bayes_design_rank(list(CCD=bayes_ccd(c("x1","x2")), F3=expand.grid(x1=c(-1,0,1),x2=c(-1,0,1))))
#' # Example 2: include an A-optimal candidate
#' bayes_design_rank(list(CCD=bayes_ccd(c("x1","x2")), A=bayes_optimal_design(2,9,"A")))
#' # Example 3: rank pseudoquadratic designs on [0,2]
#' bayes_design_rank(list(F3=expand.grid(x1=c(0,1,2),x2=c(0,1,2))), model="pseudoquadratic", region=list(x1=c(0,2),x2=c(0,2)))
bayes_design_rank <- function(designs,
                              model=c("second_order","first_order","pseudoquadratic"),
                              powers=0.5, region=NULL, grid_n=7L) {
  model <- match.arg(model)
  z <- bayes_compare_designs(designs, model=model, powers=powers,
                             region=region, grid_n=grid_n)
  z$rank_A <- rank(-z$A, ties.method="min", na.last="keep")
  z$rank_D <- rank(-z$D, ties.method="min", na.last="keep")
  z$rank_I <- rank(z$I, ties.method="min", na.last="keep")
  z$rank_G <- rank(z$G, ties.method="min", na.last="keep")
  z$rank_mean <- rowMeans(z[c("rank_A","rank_D","rank_I","rank_G")], na.rm=TRUE)
  z
}

#' Combine experimental information with an explicit run-cost model
#'
#' This planning summary never replaces the individual design diagnostics. It
#' reports a transparent information-per-cost index under one declared
#' criterion so that experimental economy can be considered alongside
#' estimability, prediction precision, and scientific constraints.
#'
#' @param design Candidate design.
#' @param criterion A, D, I, or G criterion.
#' @param cost_per_run Positive cost per experimental run.
#' @param fixed_cost Non-negative fixed experimental cost.
#' @param reference Optional reference design. If supplied, a relative
#'   information-per-cost ratio is returned.
#' @param ... Passed to `bayes_design_efficiency`.
#' @return A one-row data frame.
#' @export
#' @noRd
#' @examples
#' # Example 1: D-information per field run
#' bayes_design_cost_efficiency(bayes_ccd(c("x1","x2")), "D", cost_per_run=100)
#' # Example 2: I-precision per run with a fixed setup cost
#' bayes_design_cost_efficiency(bayes_ccd(c("x1","x2")), "I", 80, fixed_cost=500)
#' # Example 3: compare with a three-level factorial
#' bayes_design_cost_efficiency(bayes_ccd(c("x1","x2")), "A", 100, reference=expand.grid(x1=c(-1,0,1),x2=c(-1,0,1)))
bayes_design_cost_efficiency <- function(design, criterion=c("A","D","I","G"),
                                         cost_per_run=1, fixed_cost=0,
                                         reference=NULL, ...) {
  criterion <- match.arg(criterion)
  if (!is.finite(cost_per_run) || cost_per_run <= 0) .baf_stop("'cost_per_run' must be positive.")
  if (!is.finite(fixed_cost) || fixed_cost < 0) .baf_stop("'fixed_cost' must be non-negative.")
  e <- bayes_design_efficiency(design, ...)
  total <- fixed_cost + cost_per_run * e$n_runs
  information <- switch(criterion,
    A=e$A,
    D=e$D,
    I=if (is.finite(e$I) && e$I > 0) 1/e$I else NA_real_,
    G=if (is.finite(e$G) && e$G > 0) 1/e$G else NA_real_)
  out <- data.frame(criterion=criterion, n_runs=e$n_runs,
                    total_cost=total, information=information,
                    information_per_cost=information/total,
                    stringsAsFactors=FALSE)
  if (!is.null(reference)) {
    r <- bayes_design_efficiency(reference, ...)
    rt <- fixed_cost + cost_per_run * r$n_runs
    ri <- switch(criterion,
      A=r$A,
      D=r$D,
      I=if (is.finite(r$I) && r$I > 0) 1/r$I else NA_real_,
      G=if (is.finite(r$G) && r$G > 0) 1/r$G else NA_real_)
    out$relative_information_per_cost <- (information/total)/(ri/rt)
  }
  out
}

.baf_desirability_one <- function(y, spec) {
  type <- spec$type %||% "maximize"; low <- spec$low %||% min(y,na.rm=TRUE); high <- spec$high %||% max(y,na.rm=TRUE); s <- spec$shape %||% 1
  if(type=="maximize") return(pmin(1,pmax(0,(y-low)/(high-low)))^s)
  if(type=="minimize") return(pmin(1,pmax(0,(high-y)/(high-low)))^s)
  if(type=="target") {target<-spec$target;if(is.null(target)||!is.finite(target)).baf_stop("Target desirability requires 'target'.");left<-pmin(1,pmax(0,(y-low)/(target-low)));right<-pmin(1,pmax(0,(high-y)/(high-target)));return(ifelse(y<=target,left,right)^s)}
  .baf_stop("Unknown desirability type: ",type)
}

#' Bayesian multiresponse desirability optimization for fitted RSM models
#'
#' @param fits Named list of compatible RSM `bayes_fit` objects.
#' @param specs Named list of desirability specifications with `type`, `low`,
#'   `high`, optional `target`, and optional `shape`.
#' @param bounds Factor bounds shared by all fits.
#' @param weights Optional positive response weights.
#' @param grid_n Candidate grid resolution per factor.
#' @param max_draws Posterior draws used.
#' @param level Credible interval mass.
#' @return A `bayes_rsm_optimum` for overall desirability.
#' @export
#' @noRd
#' @examples
#' # Example 1: yield/protein teaching optimization
#' d <- bayes_teaching_data("ccd_multiresponse"); fy<-bayes_fit(bayes_rsm(d,"yield",c("coded_N","coded_P")),draws=120); fp<-bayes_fit(bayes_rsm(d,"protein",c("coded_N","coded_P")),draws=120); bayes_rsm_desirability(list(yield=fy,protein=fp),list(yield=list(type="maximize"),protein=list(type="target",target=12)),list(coded_N=c(-1.5,1.5),coded_P=c(-1.5,1.5)),grid_n=8,max_draws=20)
#' # Example 2: give yield twice the weight
#' bayes_rsm_desirability(list(yield=fy,protein=fp),list(yield=list(type="maximize"),protein=list(type="target",target=12)),list(coded_N=c(-1,1),coded_P=c(-1,1)),weights=c(yield=2,protein=1),grid_n=6,max_draws=30)
#' # Example 3: minimize one response
#' bayes_rsm_desirability(list(yield=fy,protein=fp),list(yield=list(type="maximize"),protein=list(type="minimize")),list(coded_N=c(-1,1),coded_P=c(-1,1)),grid_n=6,max_draws=30)
bayes_rsm_desirability <- function(fits,specs,bounds,weights=NULL,grid_n=15L,max_draws=300L,level=.95){
  if(!is.list(fits)||length(fits)<2L).baf_stop("'fits' must contain at least two RSM fits.");if(is.null(names(fits)))names(fits)<-paste0("response_",seq_along(fits));if(is.null(names(specs))||!all(names(fits)%in%names(specs))).baf_stop("'specs' must be named for every fit.")
  f0<-fits[[1]];factors<-f0$design$model_options$rsm_factors;for(f in fits)if(!inherits(f,"bayes_fit")||!f$design$type%in%c("rsm","rsm_pseudo")||!identical(f$design$model_options$rsm_factors,factors)).baf_stop("All fits must be compatible RSM models with identical factor order.")
  bounds<-.baf_rsm_validate_bounds(bounds,factors,f0$design$data);seqs<-lapply(factors,function(f)seq(bounds[[f]][1],bounds[[f]][2],length.out=as.integer(grid_n)));grid<-do.call(expand.grid,c(seqs,KEEP.OUT.ATTRS=FALSE,stringsAsFactors=FALSE));names(grid)<-factors;if(is.null(weights))weights<-rep(1,length(fits));if(is.null(names(weights)))names(weights)<-names(fits);weights<-as.numeric(weights[names(fits)]);if(any(!is.finite(weights))||any(weights<=0)).baf_stop("Weights must be positive.")
  Bs<-lapply(fits,.baf_rsm_draw_coefficients);nd<-min(c(max_draws,vapply(Bs,nrow,integer(1))));pts<-matrix(NA_real_,nd,length(factors),dimnames=list(NULL,factors));Dmax<-rep(NA_real_,nd)
  for(i in seq_len(nd)){logs<-matrix(NA_real_,nrow(grid),length(fits));for(j in seq_along(fits)){fit<-fits[[j]];pred<-apply(grid,1,function(x).baf_rsm_prediction_from_beta(Bs[[j]][i,],x,factors,fit$design$model_options$rsm_model,fit$design$model_options$rsm_powers%||%.5));dj<-.baf_desirability_one(pred,specs[[names(fits)[j]]]);logs[,j]<-weights[j]*log(pmax(dj,1e-12))};D<-exp(rowSums(logs)/sum(weights));m<-which.max(D);pts[i,]<-as.numeric(grid[m,]);Dmax[i]<-D[m]}
  alpha<-(1-level)/2;sm<-do.call(rbind,lapply(seq_along(factors),function(j){x<-pts[,j];q<-stats::quantile(x,c(alpha,.5,1-alpha),names=FALSE);data.frame(quantity=factors[j],mean=mean(x),median=q[2],lower=q[1],upper=q[3])}));qd<-stats::quantile(Dmax,c(alpha,.5,1-alpha),names=FALSE);sm<-rbind(sm,data.frame(quantity="desirability",mean=mean(Dmax),median=qd[2],lower=qd[1],upper=qd[3]));out<-list(summary=sm,optimum_draws=pts,desirability_draws=Dmax,goal="multiresponse_desirability",bounds=bounds,weights=setNames(weights,names(fits)),specs=specs,level=level);class(out)<-"bayes_rsm_optimum";out
}

#' Compare bayesAgriFlow design auditing with an installed rsmFlow object
#'
#' @param rsm_object An object accepted by rsmFlow's `rsm_design_audit` and/or
#'   extractable by `bayes_rsm_import`.
#' @param factors Optional factor columns for the bayesAgriFlow import.
#' @param model bayesAgriFlow model basis.
#' @return A list containing bayesAgriFlow audit and, when available, rsmFlow audit.
#' @export
#' @examples
#' # Example 1: works without rsmFlow by returning the local audit
#' bayes_compare_rsmflow(expand.grid(x1=c(-1,0,1),x2=c(-1,0,1)))
#' # Example 2: explicit factor columns
#' bayes_compare_rsmflow(data.frame(x1=c(-1,0,1),x2=c(0,1,-1),id=1:3),c("x1","x2"),model="first_order")
#' # Example 3: project-local rsmFlow object, when installed
#' if (FALSE) bayes_compare_rsmflow(rsm_design_object)
bayes_compare_rsmflow <- function(rsm_object,factors=NULL,model=c("second_order","first_order","pseudoquadratic")){
  model<-match.arg(model);local<-bayes_rsm_audit(bayes_rsm_import(rsm_object,factors=factors),model=model);external<-NULL;available<-requireNamespace("rsmFlow",quietly=TRUE)
  if(available){fn<-tryCatch(getExportedValue("rsmFlow","rsm_design_audit"),error=function(e)NULL);if(!is.null(fn))external<-tryCatch(fn(rsm_object),error=function(e)structure(list(message=conditionMessage(e)),class="bayes_rsmflow_error"))}
  list(bayesAgriFlow=local,rsmFlow=external,rsmFlow_available=available,note=if(available)"rsmFlow was queried dynamically; compare only definitions that use the same model basis and coding." else "rsmFlow is optional and was not installed; bayesAgriFlow audit is still available.")
}

# S3 printing ---------------------------------------------------------------
#' @export
print.bayes_rsm_design <- function(x,...) {
  cat("<bayes_rsm_design>\n")
  cat("  Type: ",x$design_type,"\n",sep="")
  cat("  Runs: ",nrow(x$runs),"\n",sep="")
  cat("  Factors: ",paste(x$factors,collapse=", "),"\n",sep="")
  if(is.finite(x$alpha))cat("  Alpha: ",format(x$alpha,digits=5),"\n",sep="")
  invisible(x)
}

#' @export
print.bayes_rsm_audit <- function(x,...) {
  cat("<bayes_rsm_audit>\n")
  cat("  Status: ",x$status,"\n",sep="")
  cat("  Runs / terms / rank: ",x$n_runs," / ",x$n_terms," / ",x$rank,"\n",sep="")
  cat("  Scaled condition number: ",format(x$condition_number_scaled,digits=5),"\n",sep="")
  cat("  Integrated prediction variance: ",format(x$information$I,digits=5),"\n",sep="")
  cat("  Approximate rotatability score: ",format(x$approximate_rotatability_score,digits=4),"\n",sep="")
  invisible(x)
}

#' @export
print.bayes_rsm_canonical <- function(x,...) {
  cat("<bayes_rsm_canonical>\n")
  print(x$summary,row.names=FALSE)
  cat("  Classification probabilities:\n")
  print(x$classification)
  invisible(x)
}

#' @export
print.bayes_rsm_optimum <- function(x,...) {
  cat("<bayes_rsm_optimum>\n")
  print(x$summary,row.names=FALSE)
  if(!is.null(x$boundary_probability))cat("  Boundary probability: ",format(x$boundary_probability,digits=4),"\n",sep="")
  invisible(x)
}
