\name{bayes_fit_ammi}
\alias{bayes_fit_ammi}
\title{AMMI fit as posterior draws of cell means (base R)}
\description{
Fits the two-way model and draws cell means from their asymptotic
posterior (normal approximation with estimated residual variance),
so stability indices inherit uncertainty. This replaces the
ammiBayes orchestration route, whose compiled dependencies did not
install in the validation environment; the estimand layer below
also accepts draws from any external AMMI/GxE fit.
}
\usage{
bayes_fit_ammi(design, draws = 2000, seed = 1)
}
\arguments{
\item{design}{A `bayes_met_design`.}
\item{draws}{Posterior draws.}
\item{seed}{Seed.}
}
\value{
A `bayes_ammi_fit` with cell-mean draws (draws x genotypes x environments array stored as a list of matrices).
}
\examples{
# Example 1: AMMI draws for the teaching MET
d <- bayes_teaching_data("met")
fit <- bayes_fit_ammi(bayes_design_met(d, "genotype", "environment",
                                       "yield"), draws = 1000)
bayes_estimand_stability(fit)

# Example 2: selection decision, top-3 probability
bayes_decide_select(fit, top_q = 3)

# Example 3: fewer axes retained
bayes_estimand_stability(fit, axes = 1)
}
