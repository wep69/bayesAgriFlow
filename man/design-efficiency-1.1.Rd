\name{design-efficiency-1.1}
\alias{bayes_design_efficiency}
\alias{bayes_compare_designs}
\alias{bayes_design_region_sensitivity}
\alias{bayes_design_rank}
\alias{bayes_design_cost_efficiency}
\alias{bayes_design_information}
\alias{bayes_rsm_assurance}
\alias{bayes_rsm_augment}
\title{Classical and Bayesian Evaluation of Experimental Matrices}
\description{Evaluate response-surface experimental matrices using classical information criteria, region-specific prediction variance, prior-informed posterior covariance, simulation-based assurance, explicit cost summaries, and sequential augmentation.}
\usage{
bayes_design_efficiency(design, reference = NULL,
  model = c("second_order", "first_order", "pseudoquadratic"),
  powers = 0.5, region = NULL, grid_n = 7L,
  style = c("standard", "briones2002"))

bayes_compare_designs(designs, reference = NULL, ...)

bayes_design_region_sensitivity(design, regions,
  criterion = c("I", "G", "trace", "A", "D"),
  model = c("second_order", "first_order", "pseudoquadratic"),
  powers = 0.5, grid_n = 7L)

bayes_design_rank(designs,
  model = c("second_order", "first_order", "pseudoquadratic"),
  powers = 0.5, region = NULL, grid_n = 7L)

bayes_design_cost_efficiency(design,
  criterion = c("A", "D", "I", "G"), cost_per_run = 1,
  fixed_cost = 0, reference = NULL, ...)

bayes_design_information(design,
  model = c("second_order", "first_order", "pseudoquadratic"),
  powers = 0.5, region = NULL, prior_sd = 2.5, sigma = 1,
  grid_n = 7L)

bayes_rsm_assurance(design,
  model = c("second_order", "first_order", "pseudoquadratic"),
  powers = 0.5, region = NULL, prior_sd = 2.5, sigma = 1,
  n_sim = 200L,
  target = c("precision", "curvature", "interior_optimum"),
  precision_threshold = 0.5, curvature_threshold = 0.1,
  curvature_probability = 0.95, interior_probability = 0.80,
  posterior_draws = 200L, seed = 20260826)

bayes_rsm_augment(design, n_add = 1L,
  criterion = c("D", "A", "I", "G", "BayesI"),
  candidate_levels = c(-1.5, -1, 0, 1, 1.5), candidates = NULL,
  model = c("second_order", "first_order", "pseudoquadratic"),
  powers = 0.5, region = NULL, prior_sd = 2.5, sigma = 1,
  seed = 20260826)
}
\arguments{
  \item{design}{Candidate response-surface design.}
  \item{reference}{Optional reference design for relative comparisons.}
  \item{model}{Model basis assumed when evaluating information.}
  \item{powers}{Pseudoquadratic transformation powers.}
  \item{region}{Prediction region.}
  \item{grid_n}{Integration-grid resolution.}
  \item{style}{Standard relative criteria or the run-adjusted convention used in the 2002 Agrociencia comparison.}
  \item{designs}{Named list of candidate designs.}
  \item{...}{Additional arguments passed to design-efficiency calculations.}
  \item{regions}{Named list of alternative prediction regions.}
  \item{criterion}{Information or augmentation criterion.}
  \item{cost_per_run}{Positive marginal cost per experimental run.}
  \item{fixed_cost}{Non-negative fixed experimental cost.}
  \item{prior_sd}{Prior standard deviation for model coefficients.}
  \item{sigma}{Planning residual standard deviation.}
  \item{n_sim}{Number of simulated future experiments.}
  \item{target}{Assurance target.}
  \item{precision_threshold}{Maximum posterior coefficient SD used by the precision target.}
  \item{curvature_threshold}{Minimum absolute canonical eigenvalue considered practically curved.}
  \item{curvature_probability}{Posterior probability required for the curvature target.}
  \item{interior_probability}{Posterior probability required for the stationary point to lie inside the region.}
  \item{posterior_draws}{Posterior coefficient draws per simulated experiment.}
  \item{seed}{Random seed.}
  \item{n_add}{Number of runs added during augmentation.}
  \item{candidate_levels}{Candidate grid levels.}
  \item{candidates}{Optional explicit candidate points.}
}
\value{Data frames or planning objects containing design criteria, criterion-specific ranks, relative efficiencies, posterior-covariance criteria, assurance probabilities, or an augmented \code{bayes_rsm_design}.}
\details{A/D criteria reward parameter information, whereas I/G criteria focus on prediction. These criteria can disagree, so the package reports them separately instead of declaring a universal winner. For \code{style="briones2002"}, relative A, I, G and covariance-determinant criteria use the reference-to-candidate precision ratio with the source article's run-count adjustment. Bayesian planning criteria additionally condition on declared coefficient priors and residual noise assumptions.}
\references{Briones-Encinia, F. and Martínez-Garza, A. (2002). Eficiencia de algunos diseños experimentales en la estimación de una superficie de respuesta. \emph{Agrociencia}, 36(2), 201--210.}
\examples{
ccd <- bayes_ccd(c("x1", "x2"))
f3 <- expand.grid(x1 = c(-1,0,1), x2 = c(-1,0,1))
bayes_design_efficiency(ccd, f3, style = "briones2002")
bayes_design_information(ccd, prior_sd = 2)
bayes_rsm_augment(ccd, n_add = 1, criterion = "I")
}
