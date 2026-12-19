\name{bayes_glmm}
\alias{bayes_glmm}
\title{Specify a generalized linear mixed model}
\description{
Specify a generalized linear mixed model
}
\usage{
bayes_glmm(data, response, fixed, group,
                       family = c("bernoulli", "binomial", "poisson",
                                  "negbinomial", "gamma", "lognormal", "beta",
                                  "zero_inflated_negbinomial",
                                  "hurdle_negbinomial", "hurdle_gamma",
                                  "beta_binomial"),
                       random_slopes = NULL, nested = NULL, crossed = NULL,
                       trials = NULL, exposure = NULL, link = NULL)
}
\arguments{
  \item{data}{A data frame.}
  \item{response}{Response column.}
  \item{fixed}{One-sided fixed-effects formula or character vector.}
  \item{group}{Character vector of random-intercept grouping factors.}
  \item{family}{One of `"bernoulli"`, `"binomial"`, `"poisson"`, `"negbinomial"`, `"gamma"`, `"lognormal"`, or `"beta"`.}
  \item{random_slopes}{Optional named list of random slopes.}
  \item{nested}{Optional nested grouping chains.}
  \item{crossed}{Optional crossed grouping factors.}
  \item{trials}{Binomial trials column.}
  \item{exposure}{Positive exposure column for count-rate models.}
  \item{link}{Optional link override.}
}
\value{
A `bayes_design`.
}
\examples{
# Example 1: negative-binomial insect counts with random block effects
dc <- bayes_teaching_data("glmm_count")
bayes_glmm(dc, "insects", ~ treatment, "block", family = "negbinomial")

# Example 2: binomial disease incidence
db <- bayes_teaching_data("glmm_binomial")
bayes_glmm(db, "infected", ~ treatment, "block", family = "binomial",
           trials = "plants")

# Example 3: Poisson model with an exposure offset
dc$exposure <- 10
bayes_glmm(dc, "insects", ~ treatment, "block", family = "poisson",
           exposure = "exposure")
}
