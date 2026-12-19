\name{bayes_design_dose}
\alias{bayes_design_dose}
\title{Declare a dose-response design}
\description{
Checks dose bracketing: if the observed response range does not
span the mid-point between asymptotes, ED estimates rely on prior
extrapolation and the design object says so.
}
\usage{
bayes_design_dose(data, dose, response, group = NULL)
}
\arguments{
\item{data}{Data frame.}
\item{dose}{Dose column name.}
\item{response}{Response column name.}
\item{group}{Optional curve identifier column.}
}
\value{
A `bayes_dose_design`.
}
\examples{
# Example 1: herbicide dose-response with hormesis
d <- bayes_teaching_data("dose_response")
bayes_design_dose(d, "dose", "biomass")

# Example 2: truncated dose range (bracketing warning case)
bayes_design_dose(d[d$dose <= 1, ], "dose", "biomass")

# Example 3: grouped curves declaration
d$curve <- "A"
bayes_design_dose(d, "dose", "biomass", group = "curve")
}
