\name{bayes_fit_two_part}
\alias{bayes_fit_two_part}
\title{Fit a two-part (zero-inflated or hurdle) model via brms}
\description{
Orchestrates the brms families `zero_inflated_negbinomial`,
`hurdle_negbinomial`, `hurdle_gamma`, `zero_inflated_poisson` and
`hurdle_poisson` with separate formulas for the zero part and the
positive part. The backend is explicit: brms/CmdStan must be
installed by the user (Suggests); nothing is installed silently.
}
\usage{
bayes_fit_two_part(data,
    response,
    fixed,
    zero_fixed = ~1,
    family = c("hurdle_negbinomial",
    "zero_inflated_negbinomial",
    "hurdle_gamma",
    "hurdle_poisson",
    "zero_inflated_poisson"),
    group = NULL,
    draws = 2000,
    seed = 1,
    ...)
}
\arguments{
\item{data}{Data frame.}
\item{response}{Response column name.}
\item{fixed}{One-sided formula for the positive/count part.}
\item{zero_fixed}{One-sided formula for the zero part.}
\item{family}{Two-part family name.}
\item{group}{Optional grouping column for a random intercept.}
\item{draws}{Posterior draws (total, across chains).}
\item{seed}{Seed.}
\item{...}{Passed to `brms::brm()`.}
}
\value{
A `bayes_two_part_fit` wrapping the brms fit.
}
\examples{
# Example 1: hurdle pest counts (requires brms + CmdStan)
if (requireNamespace("brms", quietly = TRUE) &&
    requireNamespace("cmdstanr", quietly = TRUE) &&
    !inherits(try(cmdstanr::cmdstan_path(), silent = TRUE),
              "try-error")) {
  d <- bayes_teaching_data("two_part")
  f <- bayes_fit_two_part(d, "pests", ~ treatment, ~ treatment,
                          family = "hurdle_negbinomial", draws = 1000)
  bayes_estimand_two_part(f, data.frame(treatment = "chemical"))
}

# Example 2: zero-inflated variant declaration (no fit without backend)
bayes_two_part_families()

# Example 3: the estimand layer works on predictive draws directly
set.seed(1); yrep <- matrix(rnbinom(2000, size = 2, mu = 5), ncol = 1)
yrep[sample(length(yrep), 600)] <- 0
bayes_estimand_two_part(yrep)
}
