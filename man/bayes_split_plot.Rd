\name{bayes_split_plot}
\alias{bayes_split_plot}
\title{Specify a Gaussian split-plot design}
\description{
Specify a Gaussian split-plot design
}
\usage{
bayes_split_plot(data, response, block, whole_plot, subplot,
                             whole_plot_id)
}
\arguments{
  \item{data}{A data frame.}
  \item{response}{Response column name.}
  \item{block}{Block factor.}
  \item{whole_plot}{Whole-plot treatment factor.}
  \item{subplot}{Subplot treatment factor.}
  \item{whole_plot_id}{Globally unique whole-plot experimental-unit identifier.}
}
\value{
A `bayes_design`.
}
\examples{
# Example 1
bayes_split_plot(bayes_teaching_data("split_plot"), "yield", "block",
                 "irrigation", "cultivar", "whole_plot_id")
# Example 2
des <- bayes_split_plot(bayes_teaching_data("split_plot"), "yield", "block",
                        "irrigation", "cultivar", "whole_plot_id")
bayes_design_audit(des)
# Example 3
des <- bayes_split_plot(bayes_teaching_data("split_plot"), "yield", "block",
                        "irrigation", "cultivar", "whole_plot_id")
bayes_plan(des)
}
