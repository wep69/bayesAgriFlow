\name{advanced-experimental-designs}
\alias{bayes_ccd}
\alias{bayes_box_behnken}
\alias{bayes_optimal_design}
\alias{bayes_rsm_import}
\alias{bayes_rsm_audit}
\title{Advanced Response-Surface Experimental Designs}
\description{Generate, import, and audit response-surface designs for Bayesian planning and analysis. Version 1.1.0 includes central composite, Box-Behnken, and transparent exact candidate-set A-, D-, I-, and G-optimal searches.}
\usage{
bayes_ccd(factors, center_points = 5L,
  type = c("circumscribed", "face_centered", "inscribed"),
  alpha = "rotatable", bounds = NULL, randomize = FALSE,
  seed = 20260826)

bayes_box_behnken(factors, center_points = 3L, bounds = NULL,
  randomize = FALSE, seed = 20260826)

bayes_optimal_design(factors, n_runs, criterion = c("D", "A", "I", "G"),
  candidate_levels = c(-1, 0, 1),
  model = c("second_order", "first_order"), region = NULL,
  iterations = 30L, seed = 20260826)

bayes_rsm_import(x, factors = NULL, design_name = "custom")

bayes_rsm_audit(design,
  model = c("second_order", "first_order", "pseudoquadratic"),
  powers = 0.5, region = NULL, grid_n = 7L)
}
\arguments{
  \item{factors}{Factor names or a positive integer number of factors.}
  \item{center_points}{Number of replicated center runs.}
  \item{type}{Central-composite geometry.}
  \item{alpha}{Rotatable axial distance or a positive numeric value.}
  \item{bounds}{Optional natural-scale factor bounds.}
  \item{randomize}{Whether to randomize the run order.}
  \item{seed}{Random seed for randomized or search operations.}
  \item{n_runs}{Number of candidate points retained in an optimal design.}
  \item{criterion}{A-, D-, I-, or G-optimality criterion.}
  \item{candidate_levels}{Numeric levels used to create a candidate grid.}
  \item{model}{First-order, second-order, or pseudoquadratic design basis.}
  \item{region}{Prediction region, as named bounds or explicit points.}
  \item{iterations}{Maximum exchange-search sweeps.}
  \item{x}{External design object, data frame, or matrix.}
  \item{design_name}{Descriptive label for an imported design.}
  \item{design}{A response-surface design or design matrix.}
  \item{powers}{Fractional powers used by pseudoquadratic models.}
  \item{grid_n}{Integration-grid resolution per factor.}
}
\value{Design constructors return a \code{bayes_rsm_design}; \code{bayes_rsm_audit()} returns a \code{bayes_rsm_audit} containing estimability, conditioning, term correlation, VIF, prediction-variance, FDS, VDG, approximate rotatability, and A/D/I/G information summaries.}
\details{Generated CCDs always retain explicit coded columns. Natural-scale bounds, when supplied, are an additional representation and do not replace the coded geometry used for design auditing. The optimal-design search is a reproducible base-R exchange implementation intended for transparent teaching and moderate candidate sets. Specialist design software can be compared separately.}
\examples{
ccd <- bayes_ccd(c("N", "P"), center_points = 5)
bayes_rsm_audit(ccd)
bayes_box_behnken(c("N", "P", "K"))
bayes_optimal_design(c("x1", "x2"), 9, criterion = "D")
}
