\name{bayes_compare_models}
\alias{bayes_compare_models}
\title{Compare brms-backed models by PSIS-LOO}
\description{
Compare brms-backed models by PSIS-LOO
}
\details{
Models must use the same response columns, row order, shared data columns,
and trials/exposure definitions. Predictor sets can differ. Include stable
observation IDs as shared columns when rows could otherwise be ambiguous.
Verify response scale and likelihood support before comparing models.
}
\usage{
bayes_compare_models(...)
}
\arguments{
  \item{...}{Two or more `bayes_fit` objects.}
}
\value{
A `loo_compare` table.
}
\examples{
# Example 1: compare two locally fitted models
if (FALSE) bayes_compare_models(fit_random_intercept, fit_random_slope)
# Example 2: compare Gaussian and Student-t models
if (FALSE) bayes_compare_models(fit_gaussian, fit_student)
# Example 3: assign model names before comparison
if (FALSE) {
  x <- list(simple = fit1, complex = fit2)
  do.call(bayes_compare_models, x)
}
}
