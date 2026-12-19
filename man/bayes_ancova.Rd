\name{bayes_ancova}
\alias{bayes_ancova}
\title{Specify a Bayesian ANCOVA design}
\description{
Specify a Bayesian ANCOVA design
}
\usage{
bayes_ancova(data, response, treatment, covariate, block = NULL,
                         interaction = FALSE)
}
\arguments{
  \item{data}{A data frame.}
  \item{response}{Numeric response column.}
  \item{treatment}{Qualitative treatment factor.}
  \item{covariate}{Numeric covariate.}
  \item{block}{Optional block factor.}
  \item{interaction}{Include treatment-by-covariate interaction.}
}
\value{
A `bayes_design`.
}
\examples{
# Example 1: common-slope ANCOVA
bayes_ancova(bayes_teaching_data("ancova"), "yield", "treatment", "initial_p")
# Example 2: treatment-specific slopes
bayes_ancova(bayes_teaching_data("ancova"),
    "yield",
    "treatment",
    "initial_p",
    interaction = TRUE)
# Example 3: posterior fit
bayes_fit(bayes_ancova(bayes_teaching_data("ancova"), "yield",
          "treatment", "initial_p"), draws = 500)
}
