\name{bayes_table}
\alias{bayes_table}
\title{Convert a fit to a compact table}
\description{
Convert a fit to a compact table
}
\usage{
bayes_table(fit, type = c("summary", "effects", "diagnostics", "evidence",
            "variance"), ...)
}
\arguments{
  \item{fit}{A `bayes_fit`.}
  \item{type}{`"summary"`, `"effects"`, `"diagnostics"`, `"evidence"`, or `"variance"`.}
  \item{...}{Passed to the selected function.}
}
\value{
A data frame when the selected result is tabular.
}
\examples{
# Example 1: posterior summary table
f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
               draws = 500)
bayes_table(f, "summary")

# Example 2: effect-index table
bayes_table(f, "effects")

# Example 3: diagnostic table
bayes_table(f, "diagnostics")
}
