\name{bayes_design_met}
\alias{bayes_design_met}
\title{Declare a multi-environment trial (MET) design}

\description{
Declare a multi-environment trial (MET) design.
}
\usage{
bayes_design_met(data, genotype, environment, response)
}
\arguments{
\item{data}{Data frame.}
\item{genotype}{Genotype column name.}
\item{environment}{Environment column name.}
\item{response}{Response column name.}
}
\value{
A `bayes_met_design`.
}
\examples{
# Example 1: 8 genotypes x 6 environments
d <- bayes_teaching_data("met")
bayes_design_met(d, "genotype", "environment", "yield")

# Example 2: cell means only (one rep) still declared
bayes_design_met(aggregate(yield ~ genotype + environment, d, mean),
                 "genotype", "environment", "yield")

# Example 3: missing cell is flagged
try(bayes_design_met(d[!(d$genotype == "G1" &
                         d$environment == "E1"), ],
                     "genotype", "environment", "yield"))
}
