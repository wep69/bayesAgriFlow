\name{bayes_setup_cmdstan}
\alias{bayes_setup_cmdstan}
\title{Check or explicitly install CmdStan}
\description{
This function never installs CmdStan unless `install = TRUE` is explicitly supplied. Installation is a local environment action, not a package-loading side effect.
}
\usage{
bayes_setup_cmdstan(install = FALSE, cores = 2, ...)
}
\arguments{
  \item{install}{Logical. If `TRUE`, call `cmdstanr::install_cmdstan()`.}
  \item{cores}{Positive number of compilation cores.}
  \item{...}{Additional explicit arguments passed to `cmdstanr::install_cmdstan()`.}
}
\value{
CmdStan version information invisibly, or the install result.
}
\examples{
# Example 1: inspect status without installation
if (requireNamespace("cmdstanr", quietly = TRUE)) {
  bayes_setup_cmdstan()
}

# Example 2: request installation explicitly
if (FALSE) bayes_setup_cmdstan(install = TRUE, cores = 4)

# Example 3: pass an explicit version or installation option
if (FALSE) bayes_setup_cmdstan(install = TRUE, cores = 8, overwrite = FALSE)
}
