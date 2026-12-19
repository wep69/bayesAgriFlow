\name{bayes_fit_time_to_event}
\alias{bayes_fit_time_to_event}
\title{Fit a cure-fraction AFT event-time model (base-R Metropolis)}
\description{
Weibull or lognormal accelerated failure time latency with a
group-specific cure fraction, fitted by random-walk Metropolis in
base R (no backend required). Interval censoring is handled in the
likelihood. For large hierarchical event models, an explicit
brms/Stan route remains the confirmatory option.
}
\usage{
bayes_fit_time_to_event(design,
    family = c("weibull",
    "lognormal"),
    draws = 4000,
    seed = 1)
}
\arguments{
\item{design}{A `bayes_event_design`.}
\item{family}{Latency family.}
\item{draws}{Posterior draws after burn-in.}
\item{seed}{Seed.}
}
\value{
A `bayes_event_fit` with posterior draws.
}
\examples{
# Example 1: emergence, primed vs control
d <- bayes_teaching_data("event")
des <- bayes_design_event(d, "day_lower", "day_upper", "event",
                          "treatment")
fit <- bayes_fit_time_to_event(des, draws = 2000)
bayes_estimand_event_time(fit)

# Example 2: lognormal latency
fit2 <- bayes_fit_time_to_event(des, family = "lognormal", draws = 2000)
bayes_estimand_event_time(fit2)

# Example 3: prediction by a horizon (decision layer)
bayes_predict_event_by(fit, horizon = 7, threshold = 0.7)
}
