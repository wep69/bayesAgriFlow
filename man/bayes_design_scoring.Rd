\name{bayes_design_scoring}
\alias{bayes_design_scoring}
\title{Declare a visual scoring design (raters and ordinal severity)}

\description{
Declare a visual scoring design (raters and ordinal severity).
}
\usage{
bayes_design_scoring(data, score, treatment, rater, scale_max = 100)
}
\arguments{
\item{data}{Data frame.}
\item{score}{Ordinal score column (integer categories from 0).}
\item{treatment}{Treatment column name.}
\item{rater}{Rater column name.}
\item{scale_max}{Maximum of the underlying percentage scale.}
}
\value{
A `bayes_scoring_design`.
}
\examples{
# Example 1: disease severity scored by three raters
d <- bayes_teaching_data("scoring")
bayes_design_scoring(d, "score", "treatment", "rater")

# Example 2: percentage scale declared explicitly
bayes_design_scoring(d, "score", "treatment", "rater", scale_max = 100)

# Example 3: single rater (limitation case: rater effect unidentified)
bayes_design_scoring(d[d$rater == "R1", ], "score", "treatment", "rater")
}
