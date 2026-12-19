\name{bayes_sbc_check}
\alias{bayes_sbc_check}
\title{Diagnose discrete uniformity of SBC ranks}
\description{Compare simulation-based calibration ranks with a discrete uniform null.}
\usage{bayes_sbc_check(sbc, bins = 10L, simulations = 5000L, level = 0.95, seed = 42L)}
\arguments{
\item{sbc}{Data frame from \code{bayes_sbc} for one scalar quantity.}
\item{bins}{Requested number of adjacent rank bins.}
\item{simulations}{Number of multinomial null simulations, at least 100.}
\item{level}{Simultaneous reference-band probability.}
\item{seed}{Random seed.}
}
\value{List with bin counts and bands, Pearson statistic and Monte Carlo p-value.}
\details{Requires independent replications and posterior draws. Bin probabilities
account for unequal numbers of possible ranks. Bands are simulated approximations.
Uniformity does not establish correctness of the model or inference algorithm.}
\examples{
# Example 1: discrete-uniform check of SBC ranks
s <- bayes_sbc(function() { a <- stats::rnorm(1)
                            list(truth = a, data = stats::rnorm(1, a)) },
               function(y) stats::rnorm(100, y / 2, sqrt(0.5)),
               reps = 100, seed = 1)
bayes_sbc_check(s, simulations = 1000, seed = 1)$bins
# Example 2: the associated p-value, read with the histogram
bayes_sbc_check(s, simulations = 1000, seed = 1)$p_value
# Example 3: a wrong posterior is flagged by the same check
bad <- bayes_sbc(function() { a <- stats::rnorm(1)
                              list(truth = a, data = stats::rnorm(1, a)) },
                 function(y) stats::rnorm(100, y, 0.1),
                 reps = 100, seed = 1)
bayes_sbc_check(bad, simulations = 1000, seed = 1)$p_value
}
