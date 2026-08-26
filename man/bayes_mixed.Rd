\name{bayes_mixed}
\alias{bayes_mixed}
\title{Specify a general Bayesian mixed-effects model}
\description{
This wrapper keeps fixed effects and grouping structure explicit while delegating posterior sampling to the brms/Stan backend.
}
\usage{
bayes_mixed(data, response, fixed, group = NULL,
                        random_slopes = NULL, nested = NULL, crossed = NULL,
                        residual_group = NULL,
                        family = c("gaussian", "student"))
}
\arguments{
  \item{data}{A data frame.}
  \item{response}{Response column.}
  \item{fixed}{One-sided fixed-effects formula or character vector.}
  \item{group}{Character vector of random-intercept grouping factors.}
  \item{random_slopes}{Named list mapping grouping factors to slope predictors.}
  \item{nested}{Optional list of nested grouping chains.}
  \item{crossed}{Optional character vector of crossed grouping factors.}
  \item{residual_group}{Optional factor defining heterogeneous residual SDs.}
  \item{family}{`"gaussian"` or `"student"` for this convenience wrapper.}
}
\value{
A `bayes_design`.
}
\examples{
# Example 1: random intercept and random slope by block
d <- bayes_teaching_data("mixed")
bayes_mixed(d, "yield", ~ nitrogen, group = "block",
            random_slopes = list(block = "nitrogen"))

# Example 2: Student-t mixed model
bayes_mixed(d, "yield", ~ nitrogen, group = "block", family = "student")

# Example 3: heterogeneous residual variation by nitrogen class
dh <- bayes_teaching_data("heterogeneous")
bayes_mixed(dh, "yield", ~ treatment, group = "block",
            residual_group = "treatment")
}
