\name{bayes_residual_structure}
\alias{bayes_residual_structure}
\title{Add or replace a heterogeneous residual-variance structure}
\description{
Add or replace a heterogeneous residual-variance structure
}
\usage{
bayes_residual_structure(design, variance_by = NULL)
}
\arguments{
  \item{design}{A Gaussian or Student-t `bayes_design`.}
  \item{variance_by}{Factor defining groups with distinct residual SDs. Use `NULL` to remove the heterogeneous structure.}
}
\value{
An updated `bayes_design`.
}
\examples{
# Example 1: treatment-specific residual SDs
d <- bayes_teaching_data("heterogeneous")
des <- bayes_mixed(d, "yield", ~ treatment, group = "block")
bayes_residual_structure(des, "treatment")

# Example 2: remove the residual grouping
des2 <- bayes_residual_structure(des, "treatment")
bayes_residual_structure(des2, NULL)

# Example 3: inspect the resulting routing
bayes_plan(bayes_residual_structure(des, "treatment"))
}
