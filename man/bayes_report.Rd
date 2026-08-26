\name{bayes_report}
\alias{bayes_report}
\title{Generate a reproducible Markdown analysis report}
\description{
Generate a reproducible Markdown analysis report
}
\usage{
bayes_report(fit, file = NULL, contrast_factor = NULL,
                         rope = NULL, meaningful = NULL)
}
\arguments{
  \item{fit}{A `bayes_fit`.}
  \item{file}{Output `.md` path. If `NULL`, returns the Markdown lines.}
  \item{contrast_factor}{Optional factor for posterior contrasts.}
  \item{rope}{Optional contrast ROPE.}
  \item{meaningful}{Optional meaningful-effect threshold.}
}
\value{
Invisibly returns Markdown lines; writes them when `file` is supplied.
}
\examples{
# Example 1: report returned in memory
f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
               draws = 500)
txt <- bayes_report(f, contrast_factor = "treatment")
head(txt)

# Example 2: include a scientifically defined ROPE
txt2 <- bayes_report(f, contrast_factor = "treatment", rope = c(-0.2, 0.2))
head(txt2)

# Example 3: write a temporary Markdown report
p <- tempfile(fileext = ".md")
bayes_report(f, file = p, contrast_factor = "treatment", meaningful = 0.3)
}
