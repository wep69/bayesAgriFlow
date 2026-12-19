\name{bayes_gp_draws}
\alias{bayes_gp_draws}
\title{Predict with a Gaussian process on a discrete grid}
\description{Integrate Gaussian coefficients and residual variance and average
conditional predictions over a finite grid of covariance parameters.}
\usage{
bayes_gp_draws(train, test, response, coords, fixed = ~1,
               time = NULL, group = NULL, grid, group_scale = 0,
               draws = 1000L, seed = 42L)
}
\arguments{
\item{train}{Training data frame.}
\item{test}{Prediction data frame.}
\item{response}{Numeric response column in training data.}
\item{coords}{Two numeric coordinate names in common distance units.}
\item{fixed}{One-sided formula using predictor columns only.}
\item{time}{Optional numeric time column for an exponential temporal kernel.}
\item{group}{Optional shared random intercept column.}
\item{grid}{Data frame with positive ell and amplitude, plus time_scale when time is supplied.}
\item{group_scale}{Group intercept SD relative to residual SD.}
\item{draws}{Number of joint predictive draws.}
\item{seed}{Random seed.}
}
\details{Uses a squared exponential spatial kernel and optional separable
exponential temporal kernel. Equal prior mass is assigned to each grid row.
Response centering uses the training mean. Coefficient prior SD is ten times
the residual SD. Residual variance has inverse gamma shape 2 and rate 1.
Dense matrices limit practical dataset size. Check grid and coordinate scales.}
\value{List with predictive draws, and grid rows with log marginal likelihood
conditional on the training center and normalized weights.}
\examples{
# Example 1: conditional GP draws at one new location
d <- data.frame(x = 0:4, y = c(0, 1, 0, 1, 0), z = c(1, 2, 2, 3, 2))
g <- data.frame(ell = c(1, 3), amplitude = 1)
p <- bayes_gp_draws(d[1:4, ], d[5, ], "z", c("x", "y"), grid = g,
                    draws = 200, seed = 1)
p$grid
# Example 2: grid weights show which length-scale the data support
sum(p$grid$weight)
# Example 3: prediction summary at the held-out point
c(mean = mean(p$draws), sd = stats::sd(p$draws))
}
