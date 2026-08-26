\name{bayes_practical_significance}
\alias{bayes_practical_significance}
\title{Probability of a scientifically meaningful effect}
\description{
Probability of a scientifically meaningful effect
}
\usage{
bayes_practical_significance(fit, threshold,
                                         factor = NULL, parameter = NULL)
}
\arguments{
  \item{fit}{A `bayes_fit`.}
  \item{threshold}{Non-negative absolute scientific threshold.}
  \item{factor}{Optional treatment factor.}
  \item{parameter}{Optional parameter name.}
}
\value{
A data frame.
}
\examples{
# Example 1: treatment differences larger than 0.30 yield units
f <- bayes_fit(bayes_rcbd(bayes_teaching_data("rcbd"), "yield",
               "cultivar", "block"), draws = 800)
bayes_practical_significance(f, 0.30, factor = "cultivar")

# Example 2: a more demanding threshold
bayes_practical_significance(f, 0.50, factor = "cultivar")

# Example 3: coefficient-level practical relevance
p <- setdiff(bayes_summary(f)$parameter, c("(Intercept)", "sigma"))[1]
bayes_practical_significance(f, 0.25, parameter = p)
}
