\name{bayes_plan}
\alias{bayes_plan}
\title{Create an auditable analysis plan}
\description{
Create an auditable analysis plan
}
\usage{
bayes_plan(design, engine = c("auto", "native", "bayesfactor", "brms",
           "pymc"), goal = c("estimation", "prediction"))
}
\arguments{
  \item{design}{A `bayes_design`.}
  \item{engine}{Requested engine: `"auto"`, `"native"`, `"bayesfactor"`, `"brms"`, or `"pymc"`.}
  \item{goal}{Character vector containing any of `"estimation"`, `"evidence"`, `"prediction"`, and `"decision"`.}
}
\value{
A `bayes_plan` object.
}
\examples{
# Example 1: default CRD plan
bayes_plan(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"))

# Example 2: repeated measures route to brms
bayes_plan(bayes_repeated(
  bayes_teaching_data("repeated"), "height", "plot_id", "time", "treatment"))

# Example 3: non-Gaussian GLMM route
bayes_plan(bayes_glmm(
  bayes_teaching_data("glmm_count"), "insects", ~ treatment, "block",
  family = "negbinomial"))
}
