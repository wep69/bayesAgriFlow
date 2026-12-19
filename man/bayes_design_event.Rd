\name{bayes_design_event}
\alias{bayes_design_event}
\title{Declare a time-to-event design (emergence, disease onset, phenology)}
\description{
Generic event-time design with right or interval censoring and an
optional cure (never-event) fraction. Scope boundary: this module
is deliberately generic. Seed-germination-specific workflows
(hydrothermal time, germination indices, seed-lot design) belong to
the companion germinaFlow package and are not duplicated here.
}
\usage{
bayes_design_event(data, lower, upper, event, group = NULL, cure = TRUE)
}
\arguments{
\item{data}{Data frame.}
\item{lower}{Lower bound column of the event interval.}
\item{upper}{Upper bound column; equal to `lower` for exact times.}
\item{event}{Event indicator column (1 = event observed in (lower, upper], 0 = censored at `upper`).}
\item{group}{Optional grouping column (e.g. treatment).}
\item{cure}{Logical; include a never-event fraction.}
}
\value{
A `bayes_event_design`.
}
\examples{
# Example 1: emergence with daily interval censoring and cure
d <- bayes_teaching_data("event")
bayes_design_event(d, "day_lower", "day_upper", "event", "treatment")

# Example 2: no cure fraction
bayes_design_event(d, "day_lower", "day_upper", "event", "treatment",
                   cure = FALSE)

# Example 3: pooled (no group)
bayes_design_event(d, "day_lower", "day_upper", "event")
}
