\name{bayes_bootstrap_contrasts}
\alias{bayes_bootstrap_contrasts}
\title{Posterior contrasts from a grouped Bayesian bootstrap}
\description{Compute all pairwise posterior contrasts and optional ROPE and meaningful-effect probabilities.}
\usage{
bayes_bootstrap_contrasts(x, rope = NULL, meaningful = NULL, level = 0.95)
}
\arguments{
\item{x}{A grouped bayes_bootstrap object.}
\item{rope}{Optional practical-equivalence interval.}
\item{meaningful}{Optional absolute meaningful-effect threshold.}
\item{level}{Credible interval mass.}
}
\value{An object or summary described in the function documentation.}
\details{
This interface is part of bayesAgriFlow 1.0.0. Optional brms, Stan, and Python
backends are never installed or invoked silently. Scientific interpretation
should be based on posterior uncertainty, model diagnostics, and the stated
estimand rather than on a single index.
}
\examples{
# Example 1
bb <- bayes_bootstrap(bayes_teaching_data("crd"), "yield", "treatment", draws = 500)
bayes_bootstrap_contrasts(bb)

# Example 2
bayes_bootstrap_contrasts(bb, rope = c(-0.2, 0.2))

# Example 3
bayes_bootstrap_contrasts(bb, meaningful = 0.5)
}
