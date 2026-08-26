\name{bayes_split_split_plot}
\alias{bayes_split_split_plot}
\title{Specify a Bayesian split-split-plot design}
\description{
Specify a Bayesian split-split-plot design
}
\usage{
bayes_split_split_plot(data, response, block, whole_plot, subplot,
                                   subsubplot, whole_plot_id, subplot_id)
}
\arguments{
  \item{data}{A data frame.}
  \item{response}{Response column.}
  \item{block}{Block factor.}
  \item{whole_plot}{Whole-plot treatment factor.}
  \item{subplot}{Subplot treatment factor.}
  \item{subsubplot}{Sub-subplot treatment factor.}
  \item{whole_plot_id}{Unique whole-plot experimental-unit identifier.}
  \item{subplot_id}{Unique subplot experimental-unit identifier.}
}
\value{
A `bayes_design`.
}
\examples{
# Example 1: create the teaching split-split plot
d <- bayes_teaching_data("split_split")
bayes_split_split_plot(d, "yield", "block", "irrigation", "cultivar",
                      "bioinput", "whole_plot_id", "subplot_id")

# Example 2: inspect the experimental-unit audit
des <- bayes_split_split_plot(d, "yield", "block", "irrigation", "cultivar",
                             "bioinput", "whole_plot_id", "subplot_id")
bayes_design_audit(des)

# Example 3: inspect backend routing
bayes_plan(des)
}
