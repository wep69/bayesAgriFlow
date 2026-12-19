test_that("direct block and whole plot terms receive scale priors", {
  skip_if_not(suppressWarnings(requireNamespace("brms", quietly=TRUE)))
  d <- bayes_teaching_data("split_plot")
  specs <- list(bayes_split_plot(d,"yield","block","irrigation","cultivar","whole_plot_id"),
                bayes_rcbd(bayes_teaching_data("rcbd"),"yield","cultivar","block"))
  for (des in specs) {
    p <- bayesAgriFlow:::.baf_default_brms_prior(des,bayes_prior())
    expect_true("sd" %in% p$class)
    expect_silent(brms::make_standata(bayesAgriFlow:::.baf_brms_formula(des),
      data=des$data,family=gaussian(),prior=p))
  }
})
