\name{bayes_repeated}
\alias{bayes_repeated}
\title{Specify a repeated-measures Bayesian mixed model}
\description{
Specify a repeated-measures Bayesian mixed model
}
\usage{
bayes_repeated(data, response, subject, time, treatment = NULL,
                           fixed = NULL, block = NULL, random_slope = TRUE,
                           residual_group = NULL,
                           correlation = c("none", "ar1"),
                           family = c("gaussian", "student"))
}
\arguments{
  \item{data}{A data frame.}
  \item{response}{Response column.}
  \item{subject}{Repeated experimental-unit identifier.}
  \item{time}{Numeric time variable.}
  \item{treatment}{Optional between- or within-unit treatment factor.}
  \item{fixed}{Optional one-sided fixed-effects formula. When omitted, the wrapper uses `time` alone or `treatment * time`.}
  \item{block}{Optional block factor added as a random intercept.}
  \item{random_slope}{Include a subject-specific time slope.}
  \item{residual_group}{Optional factor defining heterogeneous residual SDs.}
  \item{correlation}{`"none"` or `"ar1"`.}
  \item{family}{`"gaussian"` or `"student"`. AR(1) is restricted to Gaussian models in version 0.3.0.}
}
\value{
A `bayes_design`.
}
\examples{
# Example 1: random-intercept repeated-measures model
d <- bayes_teaching_data("repeated")
bayes_repeated(d, "height", "plot_id", "time", "treatment",
               random_slope = FALSE)

# Example 2: subject-specific time slopes
bayes_repeated(d, "height", "plot_id", "time", "treatment",
               random_slope = TRUE)

# Example 3: AR(1) residual dependence
bayes_repeated(d, "height", "plot_id", "time", "treatment",
               correlation = "ar1")
}
