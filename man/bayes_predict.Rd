\name{bayes_predict}
\alias{bayes_predict}
\title{Posterior predictions on the response scale}
\description{
Provides a common prediction interface for the native Gaussian engine and brms-backed models. For generalized models, `type = "mean"` returns expected responses on the response scale rather than link-scale coefficients.
}
\usage{
bayes_predict(fit, newdata = NULL, type = c("mean", "predictive"),
                          level = 0.95, re_formula = NA, ndraws = NULL,
                          seed = 20260824, response = NULL)
}
\arguments{
  \item{fit}{A posterior-estimation `bayes_fit`.}
  \item{newdata}{Optional prediction data. Defaults to the fitted data.}
  \item{type}{`"mean"` for posterior expected responses or `"predictive"` for posterior predictive observations.}
  \item{level}{Credible interval mass.}
  \item{re_formula}{Group-level effects specification passed to brms. The default `NA` returns population-level predictions.}
  \item{ndraws}{Optional number of draws retained from a brms posterior.}
  \item{seed}{Random seed for native posterior predictive simulation.}
\item{response}{Optional response name for multivariate brms models.}
}
\value{
A list with a row-wise summary and the prediction-draw matrix.
}
\examples{
# Example 1: fitted CRD posterior means
f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"), draws = 500)
head(bayes_predict(f)$summary)

# Example 2: predictions at nitrogen values from a polynomial model
d <- bayes_teaching_data("dose")
fp <- bayes_fit(bayes_polynomial(d, "yield", "nitrogen", 2), draws = 500)
bayes_predict(fp, data.frame(nitrogen = c(0, 100, 200)))$summary

# Example 3: response-scale predictions from a local GLMM fit
if (FALSE) bayes_predict(glmm_fit, type = "mean")
}
