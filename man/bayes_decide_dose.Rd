\name{bayes_decide_dose}
\alias{bayes_decide_dose}
\title{Dose decision under a declared loss (decision layer)}
\description{
Chooses the candidate dose minimising posterior expected loss,
where loss combines failure to reach a target effect and a
per-dose cost (e.g. phytotoxicity or input cost). The loss is
declared by the user; the function never invents one.
}
\usage{
bayes_decide_dose(fit,
    candidates,
    target_response,
    cost_per_dose = 0,
    shortfall_weight = 1)
}
\arguments{
\item{fit}{A `bayes_dose_fit`.}
\item{candidates}{Candidate doses.}
\item{target_response}{Response level to reach (at or below).}
\item{cost_per_dose}{Loss per unit dose.}
\item{shortfall_weight}{Loss per unit of response above target.}
}
\value{
A `bayes_estimand150` object with expected loss per dose.
}
\examples{
# Example 1: cheapest dose reaching biomass <= 4
d <- bayes_teaching_data("dose_response")
fit <- bayes_fit_dose_response(bayes_design_dose(d, "dose", "biomass"),
                               model = "brain_cousens", draws = 2000)
bayes_decide_dose(fit, candidates = c(1, 3, 10, 30),
                  target_response = 4, cost_per_dose = 0.05)

# Example 2: no dose cost (pure efficacy)
bayes_decide_dose(fit, candidates = c(1, 3, 10, 30),
                  target_response = 4, cost_per_dose = 0)

# Example 3: unreachable target (limitation case)
bayes_decide_dose(fit, candidates = c(0.1, 0.3),
                  target_response = 2, cost_per_dose = 0.05)
}
