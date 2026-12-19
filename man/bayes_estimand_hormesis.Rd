\name{bayes_estimand_hormesis}
\alias{bayes_estimand_hormesis}
\title{Hormesis estimand: stimulation probability and peak dose}

\description{
Hormesis estimand: stimulation probability and peak dose.
}
\usage{
bayes_estimand_hormesis(fit, delta = 0)
}
\arguments{
\item{fit}{A `bayes_dose_fit` with a hormesis model.}
\item{delta}{Minimum stimulation (response units) considered real.}
}
\value{
A `bayes_estimand150` object.
}
\examples{
# Example 1: is the low-dose stimulation real?
d <- bayes_teaching_data("dose_response")
fit <- bayes_fit_dose_response(bayes_design_dose(d, "dose", "biomass"),
                               model = "brain_cousens", draws = 2000)
bayes_estimand_hormesis(fit, delta = 0.3)

# Example 2: stricter delta
bayes_estimand_hormesis(fit, delta = 1)

# Example 3: ll4 fit has no hormesis term (limitation case)
fit2 <- bayes_fit_dose_response(bayes_design_dose(d, "dose", "biomass"),
                                model = "ll4", draws = 1000)
bayes_estimand_hormesis(fit2)
}
