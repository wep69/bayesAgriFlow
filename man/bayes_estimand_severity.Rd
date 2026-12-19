\name{bayes_estimand_severity}
\alias{bayes_estimand_severity}
\title{Latent severity estimands by treatment}
\description{
Maps the latent scale to an approximate severity percentage and
reports incidence P(score > 0) separately from severity, so a
treatment that only reduces incidence is not read as reducing
severity among diseased plots.
}
\usage{
bayes_estimand_severity(fit, prob = 0.95)
}
\arguments{
\item{fit}{A `bayes_rater_fit`.}
\item{prob}{Interval probability.}
}
\value{
A `bayes_estimand150` object.
}
\examples{
# Example 1: incidence and latent severity by treatment
d <- bayes_teaching_data("scoring")
fit <- bayes_fit_rater(bayes_design_scoring(d, "score", "treatment",
                                            "rater"), draws = 2000)
bayes_estimand_severity(fit)

# Example 2: 90% intervals
bayes_estimand_severity(fit, prob = 0.9)

# Example 3: compare with raw score means (limitation illustration)
aggregate(score ~ treatment, d, mean)
}
