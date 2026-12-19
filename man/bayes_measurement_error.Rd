\name{bayes_measurement_error}
\alias{bayes_measurement_error}
\title{Specify a predictor measurement-error model}
\description{Part of the bayesAgriFlow 1.0.0 complex-systems workflow. The scientific data structure is stored separately from the computational backend.}
\usage{
bayes_measurement_error(data, response, fixed, measured_predictor,
                        predictor_se, auxiliary_fixed = NULL,
                        group = NULL, family = c("gaussian", "student"))
}
\arguments{
\item{data}{A data frame.}
\item{response}{Main continuous response.}
\item{fixed}{Main fixed-effects formula.}
\item{measured_predictor}{Error-prone continuous predictor.}
\item{predictor_se}{Known positive standard-error column.}
\item{auxiliary_fixed}{Fixed effects for the latent predictor model.}
\item{group}{Optional grouping factors.}
\item{family}{Main Gaussian or Student-t family.}
}
\value{An auditable design object or posterior summary as described above.}
\details{
Version 1.0.0 routes this structure to optional brms/Stan. Priors, posterior predictive checks, sampler diagnostics, and sensitivity to structural assumptions should be reported explicitly. Complex models are not automatically validated by successful computation alone.
}
\examples{
# Example 1
d <- bayes_teaching_data("measurement_error")
bayes_measurement_error(d, "yield", ~ soil_n + cultivar, "soil_n", "soil_n_se")

# Example 2
bayes_measurement_error(d,
    "yield",
    ~ soil_n + cultivar,
    "soil_n",
    "soil_n_se",
    ~ organic_matter)

# Example 3
bayes_plan(bayes_measurement_error(d,
    "yield",
    ~ soil_n + cultivar,
    "soil_n",
    "soil_n_se"))
}
