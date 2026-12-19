\name{bayes_two_part_families}
\alias{bayes_two_part_families}
\title{Two-part families supported by the 1.5.0 module}

\description{
Two-part families supported by the 1.5.0 module.
}
\usage{
bayes_two_part_families()
}
\value{
Character vector of family names.
}
\examples{
# Example 1: list families
bayes_two_part_families()
# Example 2: hurdle subset
grep("^hurdle", bayes_two_part_families(), value = TRUE)
# Example 3: zero-inflated subset
grep("^zero", bayes_two_part_families(), value = TRUE)
}
