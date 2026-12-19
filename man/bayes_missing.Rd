\name{bayes_missing}
\alias{bayes_missing}
\title{Specify a one-step joint missing-data model}
\description{Part of the bayesAgriFlow 1.0.0 complex-systems workflow. The scientific data structure is stored separately from the computational backend.}
\usage{
bayes_missing(data, response, fixed, impute, imputation_models = NULL,
              group = NULL, family = c("gaussian", "student"),
              impute_response = FALSE)
}
\arguments{
\item{data}{A data frame.}
\item{response}{Main continuous response.}
\item{fixed}{Main fixed-effects formula.}
\item{impute}{Continuous predictors containing missing values.}
\item{imputation_models}{Named list of predictor submodels.}
\item{group}{Optional grouping factors.}
\item{family}{Main Gaussian or Student-t family.}
\item{impute_response}{Model missing main-response values jointly.}
}
\value{An auditable design object or posterior summary as described above.}
\details{
Version 1.0.0 routes this structure to optional brms/Stan. Priors, posterior predictive checks, sampler diagnostics, and sensitivity to structural assumptions should be reported explicitly. Complex models are not automatically validated by successful computation alone.
}
\examples{
# Example 1
d <- bayes_teaching_data("missing")
bayes_missing(d, "yield", ~ soil_n + organic_matter, "soil_n")

# Example 2
bayes_missing(d,
    "yield",
    ~ soil_n + organic_matter,
    "soil_n",
    list(soil_n = ~ organic_matter))

# Example 3
bayes_plan(bayes_missing(d, "yield", ~ soil_n + organic_matter, "soil_n"))
}
