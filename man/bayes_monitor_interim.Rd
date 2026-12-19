\name{bayes_monitor_interim}
\alias{bayes_monitor_interim}
\title{Apply the pre-registered interim rule to observed data}

\description{
Apply the pre-registered interim rule to observed data.
}
\usage{
bayes_monitor_interim(design, y, sigma = 1)
}
\arguments{
\item{design}{A `bayes_sequential_design`.}
\item{y}{Observed effect-scale observations so far.}
\item{sigma}{Observation SD.}
}
\value{
A `bayes_estimand150` object with the decision.
}
\examples{
# Example 1: interim look after 40 plots
des <- bayes_design_sequential(c(20, 40, 60), threshold = 0.975)
set.seed(1); bayes_monitor_interim(des, rnorm(40, 0.6, 1))

# Example 2: weak data, continue
set.seed(2); bayes_monitor_interim(des, rnorm(40, 0.1, 1))

# Example 3: unplanned look size is refused (limitation case)
try(bayes_monitor_interim(des, rnorm(33, 0.6, 1)))
}
