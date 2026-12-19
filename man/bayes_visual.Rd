\name{bayes_visual}
\alias{bayes_visual}
\title{Plot draws or prediction summaries without fitting a model}
\description{Plot draws or prediction summaries without fitting a model.}
\usage{
bayes_visual(x, type = "density", lang = "pt", rope = NULL,
                         file = NULL, metric = "mean", maximize = TRUE,
                         label = NULL, dpi = 600, alt = NULL, palette = NULL)
}
\arguments{
\item{x}{Numeric vector of draws (density, optimum, pareto), matrix of
  simultaneous draws by treatment (forest, interval, rank, best), parameter
  (pairs) or chain (trace, ranks). For prior, supply a named list with
  prior and posterior vectors on one scale. For prior_ppc or ppc supply
  a list with observed vector, replicated matrix (draws by observation)
  and optional group vector. Curve takes a data frame with x, mean, lower,
  upper. Map and surface take x, y and the column named by metric.}
\item{type}{Plot name. Rank gives treatment ranks, ranks compares chains.}
\item{lang}{Label language, pt or en.}
\item{rope}{Optional lower and upper limits on the plotted scale.}
\item{file}{Optional PDF, SVG (Cairo), PNG or TIFF output path.}
\item{metric}{Column for point maps, e.g. mean, sd or exceedance.}
\item{maximize}{Whether larger outcomes are preferred.}
\item{label}{Quantity including units on the supplied scale.}
\item{dpi}{Raster resolution.}
\item{alt}{Optional alternative text.}
\item{palette}{Optional palette name (accessible, viridis, gray) or a vector
  of at least two hexadecimal RGB colors. The default preserves the original
  series colors and viridis map colors. Custom map colors are interpolated.}
}
\value{Invisible bayes_visual object containing inputs, summaries and alt text.}
\details{Forest intervals are equal-tailed 95 percent intervals. Best splits
ties equally. Rank uses average ranks. Predictive checks compare observed
means to replicated means. Map coordinates must use comparable units.}
\examples{
# Example 1: posterior density with a ROPE band
set.seed(1)
bayes_visual(stats::rnorm(500, mean = 0.4), "density",
             rope = c(-0.2, 0.2))$summary
# Example 2: probability each treatment is best, from joint draws
draws <- cbind(A = stats::rnorm(500), B = stats::rnorm(500, 0.5),
               C = stats::rnorm(500, 0.2))
bayes_visual(draws, "best")$summary
# Example 3: forest intervals for the same joint draws
bayes_visual(draws, "forest")$summary
}
