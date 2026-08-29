\name{bayes_compare_rsmflow}
\alias{bayes_compare_rsmflow}
\title{Optional Crosswalk to a Project-Local rsmFlow Design Audit}
\description{Compare the bayesAgriFlow response-surface audit with an installed rsmFlow audit when a compatible rsmFlow object and exported audit function are available. rsmFlow remains optional and is never installed or activated silently.}
\usage{bayes_compare_rsmflow(rsm_object, factors = NULL,
  model = c("second_order", "first_order", "pseudoquadratic"))}
\arguments{
  \item{rsm_object}{Design object accepted by rsmFlow and/or importable by \code{bayes_rsm_import()}.}
  \item{factors}{Optional factor columns for the local import.}
  \item{model}{Model basis used by the bayesAgriFlow audit.}
}
\value{A list with the bayesAgriFlow audit, optional rsmFlow audit, backend availability, and a comparison note.}
\details{Numerical comparisons are meaningful only when both packages use identical coded coordinates, model bases, regions, and criterion definitions.}
\references{Lenth, R. V. (2009). Response-Surface Methods in R, Using rsm. \emph{Journal of Statistical Software}, 32(7), 1--17. \doi{10.18637/jss.v032.i07}.}
\examples{
x <- expand.grid(x1=c(-1,0,1), x2=c(-1,0,1))
bayes_compare_rsmflow(x)
}
