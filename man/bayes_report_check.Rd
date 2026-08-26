\name{bayes_report_check}
\alias{bayes_report_check}
\title{Audit report completeness against core Bayesian reporting items}
\description{
Audit report completeness against core Bayesian reporting items
}
\usage{
bayes_report_check(fit, rope_supplied = FALSE,
                               sensitivity_done = FALSE, ppc_done = FALSE)
}
\arguments{
  \item{fit}{A `bayes_fit`.}
  \item{rope_supplied}{Whether a justified ROPE was supplied for a decision.}
  \item{sensitivity_done}{Whether a relevant prior sensitivity analysis was completed.}
  \item{ppc_done}{Whether a posterior predictive check was reviewed.}
}
\value{
A data frame of reporting items.
}
\examples{
# Example 1: initial report audit
f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
               draws = 500)
bayes_report_check(f)

# Example 2: after PPC and sensitivity work
bayes_report_check(f, sensitivity_done = TRUE, ppc_done = TRUE)

# Example 3: decision report with a justified ROPE
bayes_report_check(f, rope_supplied = TRUE, sensitivity_done = TRUE,
                   ppc_done = TRUE)
}
