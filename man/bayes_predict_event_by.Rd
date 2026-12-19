\name{bayes_predict_event_by}
\alias{bayes_predict_event_by}
\title{Predict event probability by a horizon (decision layer)}

\description{
Predict event probability by a horizon (decision layer).
}
\usage{
bayes_predict_event_by(fit, horizon, threshold = NULL)
}
\arguments{
\item{fit}{A `bayes_event_fit`.}
\item{horizon}{Time horizon (same units as the design).}
\item{threshold}{Optional required fraction; returns P(fraction by horizon >= threshold).}
}
\value{
A `bayes_estimand150` object.
}
\examples{
# Example 1: emergence by day 7
d <- bayes_teaching_data("event")
fit <- bayes_fit_time_to_event(
  bayes_design_event(d, "day_lower", "day_upper", "event", "treatment"),
  draws = 2000)
bayes_predict_event_by(fit, horizon = 7)

# Example 2: decision probability against a 70% stand threshold
bayes_predict_event_by(fit, horizon = 10, threshold = 0.7)

# Example 3: very early horizon (limitation case: near-zero mass)
bayes_predict_event_by(fit, horizon = 2)
}
