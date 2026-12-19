\name{bayes_design_composition}
\alias{bayes_design_composition}
\title{Declare a composition design (counts with a fixed total)}

\description{
Declare a composition design (counts with a fixed total).
}
\usage{
bayes_design_composition(data, counts, group = NULL)
}
\arguments{
\item{data}{Data frame with count columns.}
\item{counts}{Character vector of count column names (categories).}
\item{group}{Optional grouping column (e.g. treatment).}
}
\value{
A `bayes_composition_design`.
}
\examples{
# Example 1: weed species composition by treatment
d <- bayes_teaching_data("composition")
bayes_design_composition(d, c("grass", "broadleaf", "sedge"), "treatment")

# Example 2: pooled composition (no group)
bayes_design_composition(d, c("grass", "broadleaf", "sedge"))

# Example 3: validation catches negative counts
try(bayes_design_composition(transform(d, grass = -1),
                             c("grass", "broadleaf", "sedge")))
}
