\name{bayes_design_audit}
\alias{bayes_design_audit}
\title{Audit an experimental design}
\description{
Checks missing values, replication, experimental-unit identifiers, hierarchy, repeated-measures indexing, grouping-factor information, response-family compatibility, and the specific balance rules used by the bundled teaching designs. The audit never modifies observations.
}
\usage{
bayes_design_audit(design)
}
\arguments{
  \item{design}{A `bayes_design` object.}
}
\value{
A `bayes_design_audit` object.
}
\examples{
# Example 1: CRD replication audit
bayes_design_audit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"))

# Example 2: repeated-measures indexing audit
bayes_design_audit(bayes_repeated(
  bayes_teaching_data("repeated"), "height", "plot_id", "time", "treatment"))

# Example 3: split-split-plot hierarchy audit
bayes_design_audit(bayes_split_split_plot(
  bayes_teaching_data("split_split"), "yield", "block", "irrigation",
  "cultivar", "bioinput", "whole_plot_id", "subplot_id"))
}
