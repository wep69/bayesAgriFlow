\name{bayes_explore}
\alias{bayes_explore}
\title{Export an offline interactive companion}
\description{Export an offline interactive companion.}
\usage{
bayes_explore(v, file = "plot.html")
}
\arguments{
\item{v}{Object returned by bayes_visual.}
\item{file}{Output HTML path. Includes supplied draws for interactive use.}
}
\value{Invisible file path.}
\details{Requires Cairo SVG support. Curves and maps include hover values.
Draws have adjustable ROPE bounds. Prior shifts and scale changes redraw
densities using illustrative affine transformations without refitting. Maps
support selection of supplied metrics, point inspection and a data table.}
\examples{
# Example 1: offline HTML explorer for a density visual
set.seed(1)
v <- bayes_visual(stats::rnorm(500, mean = 0.4), "density",
                  rope = c(-0.2, 0.2))
bayes_explore(v, tempfile(fileext = ".html"))
# Example 2: explorer for treatment-best probabilities
draws <- cbind(A = stats::rnorm(500), B = stats::rnorm(500, 0.5))
bayes_explore(bayes_visual(draws, "best"), tempfile(fileext = ".html"))
# Example 3: the file is self-contained and can be shared as-is
f <- tempfile(fileext = ".html")
bayes_explore(v, f)
file.exists(f) && file.info(f)$size > 0
}
