\name{bayes_fit_rater}
\alias{bayes_fit_rater}
\title{Fit a many-facet ordinal rater model (base-R Metropolis)}
\description{
Cumulative-logit model with treatment effects, rater severity
effects and ordered thresholds (hurdle incidence is the first
threshold: score 0 vs. above). Fitted by random-walk Metropolis.
For crossed random rater/plot structures at scale, brms
`hurdle_cumulative` through the explicit backend is the
confirmatory route.
}
\usage{
bayes_fit_rater(design, draws = 4000, seed = 1)
}
\arguments{
\item{design}{A `bayes_scoring_design`.}
\item{draws}{Posterior draws after burn-in.}
\item{seed}{Seed.}
}
\value{
A `bayes_rater_fit`.
}
\examples{
# Example 1: treatment and rater effects on severity scores
d <- bayes_teaching_data("scoring")
fit <- bayes_fit_rater(bayes_design_scoring(d, "score", "treatment",
                                            "rater"), draws = 2000)
bayes_estimand_severity(fit)

# Example 2: rater severity estimands
bayes_estimand_rater(fit)

# Example 3: incidence (score > 0) is part of the severity table
bayes_estimand_severity(fit)$table
}
