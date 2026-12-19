\name{bayes_batch}
\alias{bayes_batch}
\title{Fit one design per response}
\description{Retain successful fits when individual responses fail. Use bayes_mixed with brms to pool group effects within each fit. Use bayes_multivariate for joint inference across responses.}
\usage{bayes_batch(data, responses, design, engine = "native", workers = 1L,
            seed = 42L, ...)}
\arguments{
\item{data}{Data frame.}
\item{responses}{Unique response names.}
\item{design}{Function taking data and a response name, returning a design. Parallel workers attach bayesAgriFlow. Qualify other package functions by namespace and capture custom dependencies in the function's enclosing environment.}
\item{engine}{Explicit fitting engine.}
\item{workers}{Number of processes. Avoid nested parallelism.}
\item{seed}{Starting seed, incremented by response.}
\item{...}{Other arguments to bayes_fit.}}
\value{A status table and named results with fits and diagnostics or failure messages.}
\examples{
# Example 1: one response through the batch interface
d <- bayes_teaching_data("rcbd")
bayes_batch(d, "yield",
            function(d, y) bayes_rcbd(d, y, "cultivar", "block"))$status
# Example 2: several responses, each with its own seed
d$yield2 <- d$yield + 0.1
bayes_batch(d, c("yield", "yield2"),
            function(d, y) bayes_rcbd(d, y, "cultivar", "block"))$status
# Example 3: a failing response is reported, not fatal to the batch
bayes_batch(d, c("yield", "missing_response"),
            function(d, y) bayes_rcbd(d, y, "cultivar", "block"))$status
}
