\name{bayes_gxe}
\alias{bayes_gxe}
\title{Specify a hierarchical genotype-by-environment model}
\description{Part of the bayesAgriFlow 1.0.0 complex-systems workflow. The scientific data structure is stored separately from the computational backend.}
\usage{
bayes_gxe(data, response, genotype, environment, block = NULL,
          genotype_effect = c("random", "fixed"),
          environment_effect = c("fixed", "random"),
          interaction_effect = c("random", "fixed"),
          family = c("gaussian", "student"))
}
\arguments{
\item{data}{A multi-environment data frame.}
\item{response}{Response column.}
\item{genotype}{Genotype factor.}
\item{environment}{Environment factor.}
\item{block}{Optional block factor nested within environment.}
\item{genotype_effect}{Fixed or random genotype effect.}
\item{environment_effect}{Fixed or random environment effect.}
\item{interaction_effect}{Fixed or random G x E effect.}
\item{family}{Gaussian or Student-t family.}
}
\value{An auditable design object or posterior summary as described above.}
\details{
Version 1.0.0 routes this structure to optional brms/Stan. Priors, posterior predictive checks, sampler diagnostics, and sensitivity to structural assumptions should be reported explicitly. Complex models are not automatically validated by successful computation alone.
}
\examples{
# Example 1
d <- bayes_teaching_data("gxe")
bayes_gxe(d, "yield", "genotype", "environment", "block")

# Example 2
bayes_gxe(d, "yield", "genotype", "environment", "block", genotype_effect = "fixed")

# Example 3
bayes_plan(bayes_gxe(d, "yield", "genotype", "environment", "block"))
}
