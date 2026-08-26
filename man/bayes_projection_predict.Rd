\name{bayes_projection_predict}
\alias{bayes_projection_predict}
\title{Predict from a projection-selected submodel}
\description{
Project the reference posterior to a chosen submodel size and generate projected predictions for new predictor values.
}
\usage{
bayes_projection_predict(object, newdata, nterms = NULL, ndraws = 400,
                         seed = 20260824, ...)
}
\arguments{
  \item{object}{A \code{bayes_projection} object.}
  \item{newdata}{New predictor data accepted by projpred.}
  \item{nterms}{Number of selected terms. Defaults to the stored suggested size.}
  \item{ndraws}{Number of projected posterior draws.}
  \item{seed}{Random seed.}
  \item{...}{Additional arguments for projection or prediction.}
}
\value{
A list containing the projection object, prediction draws, selected size, new data, and seed.
}
\examples{
# Example 1
if (FALSE) bayes_projection_predict(projection, newdata=new_x)
# Example 2
if (FALSE) bayes_projection_predict(projection, newdata=new_x, nterms=5)
# Example 3
if (FALSE) bayes_projection_predict(projection, newdata=new_x, ndraws=1000)
}
