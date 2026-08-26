\name{print.bayes_plan}
\alias{print.bayes_plan}
\title{Print a bayes_plan object}
\description{
Compact console display for `bayes_plan` objects: chosen engine, goal, capability status, and reasons for routing decisions.}
\usage{
\method{print}{bayes_plan}(x, ...)
}
\arguments{
\item{x}{An object of class `bayes_plan`: auditable analysis plan.}
\item{...}{Additional arguments passed to or from other methods.}
}
\value{
The object `x`, invisibly.
}
\examples{
p <- bayes_plan(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"))
p
}
