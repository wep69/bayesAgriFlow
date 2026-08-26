\name{bayes_projection_summary}
\alias{bayes_projection_summary}
\title{Summarize a projection predictive selection path}
\description{
Summarize the projected variable-ranking path and obtain a heuristic suggested model size from \code{projpred}.
}
\usage{
bayes_projection_summary(object, stat = "elpd", pct = 0, ...)
}
\arguments{
  \item{object}{A \code{bayes_projection} object.}
  \item{stat}{Performance statistic passed to \code{projpred::suggest_size()}.}
  \item{pct}{Permitted predictive sacrifice used by the size heuristic.}
  \item{...}{Additional arguments passed to projpred summary and suggestion methods.}
}
\value{
A list containing ranking, suggested size, predictive performance summary, and an interpretation note.
}
\examples{
# Example 1
if (FALSE) bayes_projection_summary(projection)
# Example 2
if (FALSE) bayes_projection_summary(projection, stat="rmse")
# Example 3
if (FALSE) bayes_projection_summary(projection, pct=.05)
}
