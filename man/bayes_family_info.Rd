\name{bayes_family_info}
\alias{bayes_family_info}
\title{Describe response families available in version 0.3.0}
\description{
Describe response families available in version 0.3.0
}
\usage{
bayes_family_info(family = NULL)
}
\arguments{
  \item{family}{Optional family name used to filter the table.}
}
\value{
A data frame describing response support and default links.
}
\examples{
# Example 1: all families
bayes_family_info()
# Example 2: count families
subset(bayes_family_info(), family \%in\% c("poisson", "negbinomial"))
# Example 3: inspect the binomial route
bayes_family_info("binomial")
}
