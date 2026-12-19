test_that("HTML and TeX exports preserve values and escape markup", {
  value <- pi
  label <- "<script>alert('x')</script> & \\ % $ # _ { } ~ ^"
  x <- list(table = data.frame(check.names = FALSE,
                               "efeito & contraste" = c(label, "linha\nseguinte", "=1+1"),
                               valor = c(value, NA_real_, Inf)),
            methods = "Método < A & B", results = character(), notes = "Nota #1")
  html <- tempfile(fileext = ".html")
  tex <- tempfile(fileext = ".tex")
  on.exit(unlink(c(html, tex)), add = TRUE)
  bayes_export_table(x, html)
  bayes_export_table(x, tex)
  h <- paste(readLines(html, encoding = "UTF-8"), collapse = "\n")
  t <- paste(readLines(tex, encoding = "UTF-8"), collapse = "\n")
  expect_false(grepl("<script>", h, fixed = TRUE))
  expect_true(grepl("&lt;script&gt;", h, fixed = TRUE))
  expect_true(grepl("efeito &amp; contraste", h, fixed = TRUE))
  expect_true(grepl("Método &lt; A &amp; B", h, fixed = TRUE))
  expect_true(grepl("3.141592653589793", h, fixed = TRUE))
  expect_true(grepl("\\textbackslash{}", t, fixed = TRUE))
  for (s in c("\\%", "\\$", "\\#", "\\_", "\\{", "\\}", "\\textasciitilde{}", "\\textasciicircum{}"))
    expect_true(grepl(s, t, fixed = TRUE))
  expect_true(grepl("linha seguinte", t, fixed = TRUE))
  expect_true(grepl("NA", t, fixed = TRUE))
  expect_true(grepl("Inf", t, fixed = TRUE))
  expect_error(bayes_export_table(x, html), "new path")
})

test_that("Word and Excel round trips preserve text and numeric meaning", {
  skip_if_not_installed("officer")
  skip_if_not_installed("openxlsx")
  label <- "A < B & C \\ % á"
  x <- list(table = data.frame(label = c(label, "=1+1", "missing", "infinite"),
                               estimate = c(pi, 0.2, NA_real_, Inf)),
            methods = "Método & resultados", results = "Estimativa", notes = character())
  doc <- tempfile(fileext = ".docx")
  xls <- tempfile(fileext = ".xlsx")
  on.exit(unlink(c(doc, xls)), add = TRUE)
  bayes_export_table(x, doc)
  bayes_export_table(x, xls)
  words <- officer::docx_summary(officer::read_docx(doc))$text
  expect_true(label %in% words)
  expect_true("3.141592653589793" %in% words)
  data <- openxlsx::read.xlsx(xls, rows = 1:5, skipEmptyRows = FALSE, na.strings = character())
  expect_equal(data$label[1:2], c(label, "=1+1"))
  expect_equal(as.numeric(data$estimate[1:2]), c(pi, 0.2), tolerance = 1e-14)
  expect_equal(data$estimate[3:4], c("NA", "Inf"))
  con <- unz(xls, "xl/worksheets/sheet1.xml", open = "r")
  xml <- paste(readLines(con, warn = FALSE), collapse = "")
  close(con)
  expect_false(grepl("<f[ >]", xml))
})

test_that("exports reject invalid control characters and structured columns", {
  path <- tempfile(fileext = ".html")
  on.exit(unlink(path), add = TRUE)
  expect_error(bayes_export_table(list(table = data.frame(a = paste0("a", intToUtf8(1)))), path),
               "control")
  d <- data.frame(a = 1)
  d$b <- I(list(1:2))
  expect_error(bayes_export_table(list(table = d), path), "atomic")
})
