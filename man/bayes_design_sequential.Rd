\name{bayes_design_sequential}
\alias{bayes_design_sequential}
\title{Declare a sequential monitoring design with a pre-registered rule}
\description{
Simulation and rule application only: this module does not
reallocate treatments in the field (adaptive field trials remain a
later line; agronomic evidence is still thin).
}
\usage{
bayes_design_sequential(looks, threshold = 0.975, rope = 0, prior_sd = 2)
}
\arguments{
\item{looks}{Cumulative sample sizes at each interim look.}
\item{threshold}{Posterior probability threshold for declaring an effect, e.g. 0.975.}
\item{rope}{Optional ROPE half-width in effect units; the rule then requires P(effect > rope) >= threshold.}
\item{prior_sd}{Prior SD for the effect.}
}
\value{
A `bayes_sequential_design`.
}
\examples{
# Example 1: three looks, declare at posterior probability 0.975
bayes_design_sequential(c(20, 40, 60), threshold = 0.975)

# Example 2: with a practical-relevance ROPE
bayes_design_sequential(c(20, 40, 60), threshold = 0.95, rope = 0.25)

# Example 3: single look equals the fixed design
bayes_design_sequential(60, threshold = 0.975)
}
