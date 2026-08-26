\name{bayes_rope_sensitivity}
\alias{bayes_rope_sensitivity}
\title{Examine sensitivity to scientifically plausible ROPE definitions}
\description{
Examine sensitivity to scientifically plausible ROPE definitions
}
\usage{
bayes_rope_sensitivity(fit, ranges, factor = NULL, parameter = NULL)
}
\arguments{
  \item{fit}{A `bayes_fit`.}
  \item{ranges}{A list of numeric length-two ROPE vectors.}
  \item{factor}{Optional treatment factor.}
  \item{parameter}{Optional posterior parameter.}
}
\value{
A combined data frame.
}
\examples{
# Example 1: three ROPE widths for treatment contrasts
f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
               draws = 600)
bayes_rope_sensitivity(
  f,
  list(c(-0.10, 0.10), c(-0.20, 0.20), c(-0.30, 0.30)),
  factor = "treatment"
)

# Example 2: two ROPE definitions
bayes_rope_sensitivity(
  f,
  list(narrow = c(-0.10, 0.10), wide = c(-0.25, 0.25)),
  factor = "treatment"
)

# Example 3: coefficient-level sensitivity
p <- setdiff(bayes_summary(f)$parameter, c("(Intercept)", "sigma"))[1]
bayes_rope_sensitivity(f, list(c(-0.1, 0.1), c(-0.2, 0.2)), parameter = p)
}
