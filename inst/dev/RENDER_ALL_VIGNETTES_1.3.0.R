args <- commandArgs(trailingOnly = TRUE)
if (length(args) >= 1L && nzchar(args[1L])) setwd(args[1L])

stopifnot(file.exists("DESCRIPTION"), dir.exists("vignettes"))
files <- sort(list.files("vignettes", pattern = "\\.Rmd$", full.names = TRUE))
stopifnot(length(files) == 40L)

out <- file.path(getwd(), "_vignette_validation")
dir.create(out, showWarnings = FALSE, recursive = TRUE)

for (f in files) {
  message("Rendering: ", basename(f))
  rmarkdown::render(
    f,
    output_dir = out,
    quiet = FALSE,
    envir = new.env(parent = globalenv())
  )
}
message("Rendered ", length(files), " vignettes into: ", out)
