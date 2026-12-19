\name{bayes_estimand_event_time}
\alias{bayes_estimand_event_time}
\title{Event-time estimands: t10/t50/t90 and final fraction}
\description{
Unconditional quantiles of the event time (including the cure
fraction): if the cure fraction exceeds 1 - q, the q-quantile does
not exist and is reported as such rather than extrapolated.
}
\usage{
bayes_estimand_event_time(fit, q = c(.1, .5, .9), prob = 0.95)
}
\arguments{
\item{fit}{A `bayes_event_fit`.}
\item{q}{Quantile levels.}
\item{prob}{Interval probability.}
}
\value{
A `bayes_estimand150` object.
}
\examples{
# Example 1: t50 and final emergence by treatment
d <- bayes_teaching_data("event")
fit <- bayes_fit_time_to_event(
  bayes_design_event(d, "day_lower", "day_upper", "event", "treatment"),
  draws = 2000)
bayes_estimand_event_time(fit)

# Example 2: early quantiles only
bayes_estimand_event_time(fit, q = c(.1, .25))

# Example 3: high quantile may not exist under cure (limitation case)
bayes_estimand_event_time(fit, q = .9)
}
