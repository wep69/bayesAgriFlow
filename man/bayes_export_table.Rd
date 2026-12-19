\name{bayes_export_table}
\alias{bayes_export_table}
\title{Export an interpreted table with methods, results and optional notes}
\description{Export an interpreted table with methods, results and optional notes.}
\usage{
bayes_export_table(x, file)
}
\arguments{
\item{x}{Output of bayes_interpret.}
\item{file}{New path ending in .html, .tex, .docx (officer) or .xlsx (openxlsx).}
}
\value{The path invisibly. The TeX fragment requires a UTF-8 engine. Missing values are shown as NA. Numeric Excel cells remain numeric.}
\examples{
# Example 1: export an interpretation table as HTML
f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
               engine = "native", draws = 500, seed = 1)
bayes_export_table(bayes_interpret(f), tempfile(fileext = ".html"))
# Example 2: LaTeX for a manuscript table
bayes_export_table(bayes_interpret(f), tempfile(fileext = ".tex"))
# Example 3: unsupported extensions fail explicitly, not silently
tryCatch(bayes_export_table(bayes_interpret(f),
                            tempfile(fileext = ".csv")),
         error = function(e) conditionMessage(e))
}
