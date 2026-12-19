\name{bayes_simulate_sequential}
\alias{bayes_simulate_sequential}
\title{Simulate a sequential design under null and alternative}
\description{
Conjugate normal model for a standardised effect. Reports the
probability of ever declaring, expected sample size and stopping
distribution under each truth, so the cost of repeated looks is
visible before planting.
}
\usage{
bayes_simulate_sequential(design, truth = c(0, 0.5), sigma = 1, reps = 4000, seed = 1)
}
\arguments{
\item{design}{A `bayes_sequential_design`.}
\item{truth}{True effect values to simulate.}
\item{sigma}{Observation SD.}
\item{reps}{Simulation replicates.}
\item{seed}{Seed.}
}
\value{
A `bayes_estimand150` object.
}
\examples{
# Example 1: error under H0 vs power under a 0.5 effect
des <- bayes_design_sequential(c(20, 40, 60), threshold = 0.975)
bayes_simulate_sequential(des, truth = c(0, 0.5), reps = 2000)

# Example 2: stricter threshold controls repeated-look error
des2 <- bayes_design_sequential(c(20, 40, 60), threshold = 0.99)
bayes_simulate_sequential(des2, truth = c(0, 0.5), reps = 2000)

# Example 3: ROPE rule needs larger effects (limitation case)
des3 <- bayes_design_sequential(c(20, 40, 60), threshold = 0.95,
                                rope = 0.4)
bayes_simulate_sequential(des3, truth = c(0, 0.5), reps = 2000)
}
