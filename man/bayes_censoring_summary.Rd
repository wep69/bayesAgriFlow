\name{bayes_censoring_summary}
\alias{bayes_censoring_summary}
\title{Summarize censoring categories}
\description{Part of the bayesAgriFlow 1.0.0 complex-systems workflow. The scientific data structure is stored separately from the computational backend.}
\usage{
bayes_censoring_summary(x)
}
\arguments{
\item{x}{A censored design or fitted model.}
}
\value{An auditable design object or posterior summary as described above.}
\details{
Version 1.0.0 routes this structure to optional brms/Stan. Priors, posterior predictive checks, sampler diagnostics, and sensitivity to structural assumptions should be reported explicitly. Complex models are not automatically validated by successful computation alone.
}
\examples{
# Example 1
d <- bayes_teaching_data("censored")
des <- bayes_censored(d, "residue", ~ treatment, "censor", family = "lognormal")
bayes_censoring_summary(des)

# Example 2
bayes_censoring_summary(bayes_censored(d, "residue", ~ treatment,
                        "censor", group = "block", family = "lognormal"))

# Example 3
if (FALSE) bayes_censoring_summary(censored_fit)
}
