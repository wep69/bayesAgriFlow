\name{bayes_decide_select}
\alias{bayes_decide_select}
\title{Genotype selection decision: P(top-q) under B-WAASY}

\description{
Genotype selection decision: P(top-q) under B-WAASY.
}
\usage{
bayes_decide_select(fit, top_q = 3, weight_yield = 50)
}
\arguments{
\item{fit}{A `bayes_ammi_fit`.}
\item{top_q}{Size of the selected set.}
\item{weight_yield}{B-WAASY yield weight.}
}
\value{
A `bayes_estimand150` object with selection probabilities.
}
\examples{
# Example 1: probability of being in the top 3
d <- bayes_teaching_data("met")
fit <- bayes_fit_ammi(bayes_design_met(d, "genotype", "environment",
                                       "yield"), draws = 1000)
bayes_decide_select(fit, top_q = 3)

# Example 2: single winner probability
bayes_decide_select(fit, top_q = 1)

# Example 3: stability-heavy selection
bayes_decide_select(fit, top_q = 3, weight_yield = 20)
}
