\name{bayes_projection_select}
\alias{bayes_projection_select}
\title{Run projection predictive variable selection}
\description{
Use an optional \code{projpred} reference-model workflow to search for smaller projected submodels from a brms-backed reference fit.
}
\usage{
bayes_projection_select(fit, cross_validate = TRUE,
                        cv_method = c("LOO", "kfold"), K = 10,
                        method = c("forward", "L1"), nterms_max = NULL,
                        validate_search = TRUE, seed = 20260824, ...)
}
\arguments{
  \item{fit}{A brms-backed reference \code{bayes_fit}.}
  \item{cross_validate}{Use cross-validated variable selection when TRUE.}
  \item{cv_method}{Cross-validation method, LOO or kfold.}
  \item{K}{Number of folds for k-fold validation.}
  \item{method}{Projection search method.}
  \item{nterms_max}{Optional maximum number of predictor terms.}
  \item{validate_search}{Whether to validate the search path when supported.}
  \item{seed}{Random seed.}
  \item{...}{Additional arguments passed to \code{projpred::cv_varsel()} or \code{projpred::varsel()}.}
}
\value{
A \code{bayes_projection} object retaining the selection object, reference model, ranking, and suggested size.
}
\examples{
# Example 1
if (FALSE) bayes_projection_select(reference_fit)
# Example 2
if (FALSE) bayes_projection_select(reference_fit, cv_method="kfold", K=5)
# Example 3
if (FALSE) bayes_projection_select(reference_fit,
    cross_validate=FALSE,
    method="L1",
    nterms_max=8)
}
