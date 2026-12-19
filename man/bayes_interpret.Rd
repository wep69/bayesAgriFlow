\name{bayes_interpret}
\alias{bayes_interpret}
\title{Interpret posterior tables and prepare manuscript text}
\description{Interpret posterior tables and prepare manuscript text.}
\usage{
bayes_interpret(fit, type = c("summary", "effects", "contrasts",
                                         "diagnostics", "evidence", "variance"),
                            factor = NULL, rope = NULL, parameter = NULL,
                            level = 0.95, lang = c("pt", "en"), notes = TRUE,
                            pareto_k = NULL, k_limit = NA_real_, mcse_limit = NA_real_)
}
\arguments{
\item{fit}{A bayes_fit for one response.}
\item{type}{Table type. Evidence requires a BayesFactor fit.}
\item{factor}{Factor for contrasts.}
\item{rope}{Optional increasing finite limits enclosing zero for one effect or contrasts.}
\item{parameter}{Coefficient name for an effect-specific ROPE.}
\item{level}{Central credible mass between zero and one.}
\item{lang}{Portuguese or English.}
\item{notes}{Include explanatory notes.}
\item{pareto_k}{Optional Pareto diagnostics from the same model.}
\item{k_limit}{Upper Pareto threshold from the LOO analysis.}
\item{mcse_limit}{Absolute upper tolerance only for commensurate parameters.}
}
\value{List containing table, methods, results, notes and type.}
\details{Diagnostic extrema omit missing values but incomplete metrics cannot receive green. Limits are screening aids. The largest MCSE may mix units. Review the original parameter table. No backend is fitted by this function.}
\examples{
# Example 1: plain-language summary of a native CRD fit
f <- bayes_fit(bayes_crd(bayes_teaching_data("crd"), "yield", "treatment"),
               engine = "native", draws = 500, seed = 1)
bayes_interpret(f)$results
# Example 2: contrasts against a stated ROPE
bayes_interpret(f, "contrasts", "treatment", c(-0.2, 0.2))$results
# Example 3: diagnostics wording in English
bayes_interpret(f, "diagnostics", lang = "en")$table
}
