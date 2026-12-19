\name{bayes_start}
\alias{bayes_start}
\title{Plan a first Bayesian analysis}
\description{The guide asks about randomization. With a native design, it simulates 100 prior predictive draws using empirical response scaling. Other engines are planned only. A pilot timing multiplied by 40 includes fixed overhead and can overestimate runtime. Sub-resolution times give NA. Simulation sets the R random seed.}
\usage{
bayes_start(design = NULL, lang = c("pt", "en"), explain = TRUE,
                        quick = FALSE, prior = bayes_prior(), seed = 42L)
}
\arguments{
  \item{design}{A bayes_design or NULL to see entry points.}
  \item{explain}{Include plain-language guidance.}
  \item{quick}{Run a 100-draw native pilot for software verification only.}
  \item{prior}{Prior specification. Review engine-specific settings before use.}
  \item{seed}{Random seed for simulation.}
  \item{lang}{Portuguese (pt) or English (en) for guide text.}
}
\value{A list of choices or an analysis plan, engine, prior, guidance and applicable simulation summaries.}
\examples{
# Example 1: guided entry without a design yet
bayes_start()
# Example 2: guidance for a randomized complete block design
d <- bayes_rcbd(bayes_teaching_data("rcbd"), "yield", "cultivar", "block")
bayes_start(d, quick = TRUE)$guidance
# Example 3: inspect the prior the guide would use, before fitting
bayes_start(d, quick = TRUE)$prior_summary
}
