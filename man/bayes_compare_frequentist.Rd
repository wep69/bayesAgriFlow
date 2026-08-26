\name{bayes_compare_frequentist}
\alias{bayes_compare_frequentist}
\title{Frequentist crosswalk for teaching}
\description{
Fits a conventional frequentist model to the same teaching structure when a reasonably direct comparator is available. The frequentist result is never used to select, calibrate, or validate the Bayesian conclusion.
}
\usage{
bayes_compare_frequentist(fit)
}
\arguments{
  \item{fit}{A `bayes_fit`.}
}
\value{
A list containing a conventional model, a summary object when available, and an explicit statement of the crosswalk's limitations.
}
\examples{
# Example 1: CRD ANOVA crosswalk
f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"), draws = 500)
bayes_compare_frequentist(f)$anova

# Example 2: split-plot error-stratum crosswalk
if (FALSE) bayes_compare_frequentist(split_plot_fit)

# Example 3: mixed-model crosswalk when lme4 is installed
if (FALSE) bayes_compare_frequentist(mixed_fit)
}
