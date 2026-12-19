\name{bayes_estimand_ed}
\alias{bayes_estimand_ed}
\title{Effective-dose estimands (ED10/ED50/ED90)}

\description{
Effective-dose estimands (ED10/ED50/ED90).
}
\usage{
bayes_estimand_ed(fit, p = c(.1, .5, .9), prob = 0.95)
}
\arguments{
\item{fit}{A `bayes_dose_fit`.}
\item{p}{Effect levels (proportion of the asymptote span).}
\item{prob}{Interval probability.}
}
\value{
A `bayes_estimand150` object.
}
\examples{
# Example 1: ED50 with interval
d <- bayes_teaching_data("dose_response")
fit <- bayes_fit_dose_response(bayes_design_dose(d, "dose", "biomass"),
                               model = "brain_cousens", draws = 2000)
bayes_estimand_ed(fit, p = 0.5)

# Example 2: ED10/50/90 profile
bayes_estimand_ed(fit)

# Example 3: ED90 near the asymptote is fragile (limitation case)
bayes_estimand_ed(fit, p = 0.9)
}
