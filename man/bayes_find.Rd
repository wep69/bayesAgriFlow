\name{bayes_find}
\alias{bayes_find}
\title{Find a task in the learning path}
\description{Search common Portuguese and English agricultural questions by keyword. Multiple matches are possible.}
\usage{
bayes_find(query, lang = c("pt", "en"))
}
\arguments{
  \item{query}{One phrase such as dose or compare cultivars.}
  \item{lang}{Portuguese (pt) or English (en) for guide text.}
}
\value{A data frame with tasks, function names and vignette identifiers.}
\examples{
# Example 1: find the count-data route in Portuguese
bayes_find("tenho contagens")
# Example 2: the same search in English
bayes_find("compare cultivars", "en")
# Example 3: spatial questions route to the spatial vignettes
bayes_find("mapa espacial do ensaio")
}
