\name{bayes_glossary}
\alias{bayes_glossary}
\title{Look up Bayesian terminology}
\description{Search by abbreviation or commonly used term. Unknown terms yield zero rows.}
\usage{
bayes_glossary(term = NULL, lang = c("pt", "en"))
}
\arguments{
  \item{term}{A term or NULL for the whole glossary.}
  \item{lang}{Portuguese (pt) or English (en) for guide text.}
}
\value{A data frame of terms and explanations.}
\examples{
# Example 1: one term, in Portuguese by default
bayes_glossary("ROPE")
# Example 2: the same term in English
bayes_glossary("ROPE", "en")
# Example 3: the whole glossary as a data frame
head(bayes_glossary())
}
