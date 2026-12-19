\name{bayes_sbc_native}
\alias{bayes_sbc_native}
\title{Run simulation-based calibration through the native engine}
\description{Simulate a fixed-design Gaussian model and fit it with the native engine.}
\usage{bayes_sbc_native(design, prior, parameters = NULL, reps = 100L,
  draws = 500L, seed = 42L)}
\arguments{
\item{design}{Supported Gaussian fixed design. The response is replaced.}
\item{prior}{Prior with explicit native_center and native_reference_sd.}
\item{parameters}{Coefficient names or .sigma. NULL selects all.}
\item{reps}{Number of independent simulations.}
\item{draws}{Posterior draws per fit.}
\item{seed}{Nonnegative integer seed.}
}
\value{Data frame of ranks, estimates and coverage by replication and parameter.}
\details{Split results by parameter for \code{bayes_sbc_check}. Fixed prior
settings prevent response-dependent prior calibration during simulation.
Predictor values are held fixed. This checks computation under the assumed
model and does not assess its adequacy for field data.}
\examples{
# Example 1: SBC of the native engine under a fixed prior
d <- data.frame(dose = seq(-1, 1, length.out = 20), yield = rep(0, 20))
prior <- bayes_prior(native_center = 0, native_reference_sd = 1)
s <- bayes_sbc_native(bayes_regression(d, "yield", "dose"), prior,
                      reps = 30, draws = 99, seed = 1)
head(s)
# Example 2: check the slope ranks against the uniform reference
bayes_sbc_check(subset(s, parameter == "dose"),
                simulations = 500, seed = 1)$bins
# Example 3: a blocked design keeps its structure during simulation
rcbd <- bayes_teaching_data("rcbd")
s2 <- bayes_sbc_native(
  bayes_rcbd(rcbd, "yield", "cultivar", "block"), prior,
  reps = 10, draws = 99, seed = 1)
unique(s2$parameter)
}
