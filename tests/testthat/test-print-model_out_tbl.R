test_that("a model_out_tbl prints its output types, models and task IDs", {
  expect_snapshot(print(mixed_tbl()))

  header <- tbl_sum(mixed_tbl())
  expect_equal(
    unname(header["Output types"]),
    paste0("[6] quantile, cdf, mean, ", cli::symbol$ellipsis)
  )
  expect_equal(unname(header["Models"]), "[1] team1-model")
  expect_equal(unname(header["Task IDs"]), "location")
})

test_that("a model_out_tbl without output_type or model_id still prints", {
  x <- mixed_tbl()
  x$output_type <- NULL
  x$model_id <- NULL
  expect_equal(names(tbl_sum(x)), c("A model_out_tbl", "Task IDs"))
})

test_that("header lines with no value are left out", {
  x <- mixed_tbl()
  x$location <- NULL
  expect_false("Task IDs" %in% names(tbl_sum(x)))

  ordinal <- as_model_out_pmf(
    pmf_tbl(),
    output_type_id_order = c("low", "moderate", "high")
  )
  attr(ordinal, "output_type_id_order") <- NULL
  expect_false("output_type_id_order" %in% names(tbl_sum(ordinal)))
})

test_that("a subclass is named in the first line, in place of output types", {
  header <- tbl_sum(as_model_out_quantile(one_type("quantile")))
  expect_equal(
    names(header),
    c("A quantile model_out_tbl", "Models", "Task IDs")
  )
  ordinal <- as_model_out_pmf(
    pmf_tbl(),
    output_type_id_order = c("low", "moderate", "high")
  )
  expect_equal(names(tbl_sum(ordinal))[1], "An ordinal pmf model_out_tbl")
})

test_that("each subclass prints its header above the rows", {
  expect_snapshot({
    print(as_model_out_quantile(one_type("quantile")))
    print(as_model_out_cdf(one_type("cdf")))
    print(as_model_out_mean(one_type("mean")))
    print(as_model_out_median(one_type("median")))
    print(as_model_out_pmf(pmf_tbl()))
    print(
      as_model_out_pmf(
        pmf_tbl(),
        output_type_id_order = c("low", "moderate", "high")
      )
    )
    print(as_model_out_sample(sample_tbl()), n = 3)
    print(
      suppressMessages(
        as_model_out_sample(sample_tbl(), compound_taskid_set = "location")
      ),
      n = 3
    )
  })
})

test_that("the models line shows the count, then the first three models", {
  x <- one_type("quantile")
  x <- vctrs::vec_rbind(x, x, x, x)
  x$model_id <- c("team1-model", "team2-model", "team3-model", "team4-model")
  header <- tbl_sum(as_model_out_quantile(x))
  expect_equal(
    unname(header["Models"]),
    paste0(
      "[4] team1-model, team2-model, team3-model, ",
      cli::symbol$ellipsis
    )
  )

  header <- tbl_sum(as_model_out_quantile(x[1:3, ]))
  expect_equal(
    unname(header["Models"]),
    "[3] team1-model, team2-model, team3-model"
  )

  x <- one_type("quantile")
  x <- vctrs::vec_rbind(!!!rep(list(x), 12))
  x$model_id <- sprintf("team%d-model", 1:12)
  expect_snapshot(print(as_model_out_quantile(x), n = 3))
})

test_that("sample headers count compound modeling tasks", {
  # Both models submit to the same compound modeling tasks. In marginal
  # output, each is one combination of `location` and `horizon`.
  marginal <- tbl_sum(as_model_out_sample(sample_tbl()))
  expect_equal(unname(marginal["Compound modeling tasks"]), "4")

  # With `compound_taskid_set = "location"`, each is one `location`.
  joint <- tbl_sum(suppressMessages(
    as_model_out_sample(sample_tbl(), compound_taskid_set = "location")
  ))
  expect_equal(unname(joint["compound_taskid_set"]), "location")
  expect_equal(unname(joint["joint_across"]), "horizon")
  expect_equal(unname(joint["Compound modeling tasks"]), "2")
})

test_that("joint_across includes task IDs that are NA in every row", {
  x <- sample_tbl()
  x$age_group <- NA_character_
  joint <- tbl_sum(suppressMessages(
    as_model_out_sample(x, compound_taskid_set = "location")
  ))
  expect_equal(unname(joint["joint_across"]), "horizon, age_group")
})

test_that("a joint sample prints after a column of its set is dropped", {
  joint <- suppressMessages(
    as_model_out_sample(sample_tbl(), compound_taskid_set = "location")
  )
  joint$location <- NULL
  header <- tbl_sum(joint)
  expect_equal(unname(header["compound_taskid_set"]), "location (missing)")
  expect_equal(unname(header["joint_across"]), "horizon")
  expect_equal(unname(header["Compound modeling tasks"]), "1")
})

test_that("an object without a model_id column prints without a models line", {
  quantile <- as_model_out_quantile(one_type("quantile"))
  quantile$model_id <- NULL
  expect_false("Models" %in% names(tbl_sum(quantile)))

  marginal <- as_model_out_sample(sample_tbl())
  marginal$model_id <- NULL
  expect_false("Models" %in% names(tbl_sum(marginal)))
})

test_that("a joint sample prints after its compound_taskid_set is removed", {
  joint <- suppressMessages(
    as_model_out_sample(sample_tbl(), compound_taskid_set = "location")
  )
  attr(joint, "compound_taskid_set") <- NULL
  header <- tbl_sum(joint)
  expect_false("compound_taskid_set" %in% names(header))
  expect_equal(unname(header["joint_across"]), "location, horizon")
  expect_equal(unname(header["Compound modeling tasks"]), "1")
})

test_that("the output_type_id_order line shows the count, first and last", {
  levels <- paste0("bin_", 1:40)
  x <- as_model_out_tbl(data.frame(
    model_id = "team1-model",
    location = "US",
    output_type = "pmf",
    output_type_id = levels,
    value = 1 / 40
  ))
  header <- tbl_sum(as_model_out_pmf(x, output_type_id_order = levels))
  expect_equal(
    unname(header["output_type_id_order"]),
    paste0("[40] bin_1, bin_2, ", cli::symbol$ellipsis, ", bin_40")
  )

  header <- tbl_sum(
    as_model_out_pmf(
      pmf_tbl(),
      output_type_id_order = c("low", "moderate", "high")
    )
  )
  expect_equal(
    unname(header["output_type_id_order"]),
    "[3] low, moderate, high"
  )
})

test_that("a zero-row model_out_tbl counts no output types or models", {
  header <- tbl_sum(mixed_tbl()[0L, ])
  expect_equal(unname(header["Output types"]), "[0]")
  expect_equal(unname(header["Models"]), "[0]")
})

test_that("objects of other packages with a subclass name get no header", {
  for (class in c(
    "quantile",
    "cdf",
    "mean",
    "median",
    "nominal",
    "ordinal",
    "marginal",
    "joint"
  )) {
    plain <- tibble::tibble(a = 1)
    x <- plain
    class(x) <- c(class, class(x))
    expect_equal(tbl_sum(x), tbl_sum(plain), info = class)
  }
})
