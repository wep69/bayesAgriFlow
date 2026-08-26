\name{bayes_rope}
\alias{bayes_rope}
\title{Region of practical equivalence assessment}
\description{
ROPE limits must be supplied in scientifically meaningful units. Version 0.3.0 deliberately has no universal automatic ROPE for treatment contrasts.
}
\usage{
bayes_rope(fit, range, factor = NULL, parameter = NULL)
}
\arguments{
  \item{fit}{A `bayes_fit`.}
  \item{range}{Numeric length-two ROPE.}
  \item{factor}{Optional treatment factor. If supplied, all pairwise contrasts are evaluated.}
  \item{parameter}{Optional exact posterior parameter name.}
}
\value{
A data frame.
}
\examples{
# Example 1: treatment-contrast ROPE
f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
               draws = 800)
bayes_rope(f, c(-0.20, 0.20), factor = "treatment")

# Example 2: narrower scientific equivalence region
bayes_rope(f, c(-0.10, 0.10), factor = "treatment")

# Example 3: coefficient-level ROPE
p <- setdiff(bayes_summary(f)$parameter, c("(Intercept)", "sigma"))[1]
bayes_rope(f, c(-0.10, 0.10), parameter = p)
}
