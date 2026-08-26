\name{bayes_pp_check}
\alias{bayes_pp_check}
\title{Posterior predictive check summaries}
\description{
Returns observed and replicated summaries. Version 0.3.0 keeps the returned replicated draws so users can construct design-specific checks rather than relying on a single generic graphic.
}
\usage{
bayes_pp_check(fit, ndraws = 200, seed = 20260824)
}
\arguments{
  \item{fit}{A posterior-estimation `bayes_fit`.}
  \item{ndraws}{Number of posterior predictive draws.}
  \item{seed}{Random seed for the native engine.}
}
\value{
A list with observed summaries, replicated summaries, and draw matrix.
}
\examples{
# Example 1: CRD posterior predictive check
f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
               draws = 600)
ppc <- bayes_pp_check(f, ndraws = 100)
ppc$observed

# Example 2: inspect replicated mean distribution
summary(ppc$replicated$mean)

# Example 3: RCBD posterior predictive check
f2 <- bayes_fit(bayes_rcbd(bayes_teaching_data("rcbd"), "yield",
                "cultivar", "block"), draws = 600)
bayes_pp_check(f2, ndraws = 50)$replicated
}
