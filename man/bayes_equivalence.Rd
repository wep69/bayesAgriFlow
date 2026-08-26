\name{bayes_equivalence}
\alias{bayes_equivalence}
\title{Make an explicit posterior-equivalence decision}
\description{
A decision is returned only relative to the user-specified ROPE and required posterior mass. The function does not claim universal scientific equivalence.
}
\usage{
bayes_equivalence(fit, range, probability = 0.95,
                              factor = NULL, parameter = NULL)
}
\arguments{
  \item{fit}{A `bayes_fit`.}
  \item{range}{Numeric length-two ROPE.}
  \item{probability}{Required posterior mass inside the ROPE.}
  \item{factor}{Optional treatment factor.}
  \item{parameter}{Optional parameter name.}
}
\value{
A data frame with an equivalence decision.
}
\examples{
# Example 1: pairwise treatment equivalence
f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
               draws = 800)
bayes_equivalence(f, c(-0.20, 0.20), probability = 0.90, factor = "treatment")

# Example 2: stricter posterior mass
bayes_equivalence(f, c(-0.20, 0.20), probability = 0.95, factor = "treatment")

# Example 3: parameter-level equivalence
p <- setdiff(bayes_summary(f)$parameter, c("(Intercept)", "sigma"))[1]
bayes_equivalence(f, c(-0.10, 0.10), probability = 0.90, parameter = p)
}
