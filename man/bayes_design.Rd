\name{bayes_design}
\alias{bayes_design}
\title{Specify an experimental design or hierarchical model structure}
\description{
Creates an explicit design object. Experimental roles, response family, grouping structure, residual structure, and computationally relevant model options are stored separately from the statistical backend. This separation lets the same scientific design be routed to different validated engines as capabilities are added in later releases.
}
\usage{
bayes_design(data, response, treatment = NULL, block = NULL,
                         row = NULL, column = NULL, factors = NULL,
                         whole_plot = NULL, subplot = NULL,
                         whole_plot_id = NULL, subsubplot = NULL,
                         subplot_id = NULL, strip_row = NULL,
                         strip_column = NULL, strip_row_id = NULL,
                         strip_column_id = NULL, quantitative = NULL,
                         covariate = NULL, fixed = NULL, group = NULL,
                         random_slopes = NULL, nested = NULL, crossed = NULL,
                         subject = NULL, time = NULL, residual_group = NULL,
                         correlation = c("none", "ar1"), ar_order = 1L,
                         trials = NULL, exposure = NULL,
                         family = c("gaussian", "student", "bernoulli",
                                    "binomial", "poisson", "negbinomial",
                                    "gamma", "lognormal", "beta",
                                    "zero_inflated_negbinomial",
                                    "hurdle_negbinomial", "hurdle_gamma",
                                    "beta_binomial"),
                         link = NULL, degree = 2L,
                         ancova_interaction = FALSE,
                         type = c("crd", "rcbd", "latin_square",
                                  "factorial", "split_plot", "regression",
                                  "polynomial", "ancova", "qual_quant",
                                  "mixed", "repeated", "split_split",
                                  "strip_plot", "glmm", "nonlinear",
                                  "smooth", "gp", "bart"),
                         future_roles = list())
}
\arguments{
  \item{data}{A data frame.}
  \item{response}{Name of the response column.}
  \item{treatment}{Name of the treatment factor for CRD, RCBD, Latin square, ANCOVA, or qualitative-by-quantitative models.}
  \item{block}{Name of the block factor when applicable.}
  \item{row}{Name of the Latin-square row factor.}
  \item{column}{Name of the Latin-square column factor.}
  \item{factors}{Character vector of qualitative factorial predictors.}
  \item{whole_plot}{Name of the whole-plot treatment factor.}
  \item{subplot}{Name of the subplot treatment factor.}
  \item{whole_plot_id}{Globally unique whole-plot experimental-unit identifier.}
  \item{subsubplot}{Name of the sub-subplot treatment factor for split-split plots.}
  \item{subplot_id}{Globally unique subplot experimental-unit identifier for split-split plots.}
  \item{strip_row}{Name of the treatment randomized to row-oriented strips.}
  \item{strip_column}{Name of the treatment randomized to column-oriented strips.}
  \item{strip_row_id}{Identifier for row-oriented strip experimental units.}
  \item{strip_column_id}{Identifier for column-oriented strip experimental units.}
  \item{quantitative}{Name of a quantitative predictor for regression models.}
  \item{covariate}{Name of a quantitative covariate for ANCOVA.}
  \item{fixed}{Fixed-effect specification for mixed, repeated, and GLMM models. Supply a one-sided formula or a character vector of column names.}
  \item{group}{Character vector of random-intercept grouping factors.}
  \item{random_slopes}{Named list mapping grouping factors to random-slope predictors,
    for example `list(block = "dose")`.}
  \item{nested}{Optional list of nested grouping chains such as `list(c("site",
    "block"))`.}
  \item{crossed}{Optional character vector of crossed random-intercept factors.}
  \item{subject}{Subject or experimental-unit identifier for repeated measures.}
  \item{time}{Time variable for repeated measures.}
  \item{residual_group}{Optional factor used to model heterogeneous residual standard deviations in Gaussian or Student-t models.}
  \item{correlation}{Residual correlation structure. Version 0.3.0 supports `"none"` and `"ar1"` for repeated-measures models.}
  \item{ar_order}{Autoregressive order. Version 0.3.0 uses order 1 for the repeated-measures convenience API.}
  \item{trials}{Binomial trials column.}
  \item{exposure}{Optional positive exposure column used as a log offset for Poisson and negative-binomial models.}
  \item{family}{Response family. Supported values are `"gaussian"`, `"student"`, `"bernoulli"`, `"binomial"`, `"poisson"`, `"negbinomial"`, `"gamma"`, `"lognormal"`, and `"beta"`.}
  \item{link}{Optional link override stored for the brms family constructor.}
  \item{degree}{Polynomial degree (1 to 3) for polynomial designs.}
  \item{ancova_interaction}{Logical; include treatment-by-covariate interaction.}
  \item{type}{Design/model type.}
  \item{future_roles}{Optional named list of recognized future design roles. They are stored but not silently used by version 0.3.0.}
}
\value{
An object of class `bayes_design`.
}
\examples{
# Example 1: completely randomized design
d1 <- bayes_teaching_data("crd")
bayes_design(d1, "yield", treatment = "treatment", type = "crd")

# Example 2: repeated measures with a subject-specific time slope
d2 <- bayes_teaching_data("repeated")
bayes_design(d2, "height", fixed = ~ treatment * time,
             subject = "plot_id", time = "time",
             group = "plot_id", random_slopes = list(plot_id = "time"),
             type = "repeated")

# Example 3: negative-binomial mixed model
d3 <- bayes_teaching_data("glmm_count")
bayes_design(d3, "insects", fixed = ~ treatment, group = "block",
             family = "negbinomial", type = "glmm")
}
