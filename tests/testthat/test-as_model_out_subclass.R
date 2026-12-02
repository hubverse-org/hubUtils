base_class <- c("model_out_tbl", "tbl_df", "tbl", "data.frame")

# One row per output type, with a character `output_type_id` as in a
# `model_out_tbl` collected from a hub holding several output types.
mixed_tbl <- function() {
  as_model_out_tbl(data.frame(
    model_id = "team1-model",
    location = "US",
    output_type = c("quantile", "cdf", "mean", "median", "pmf", "sample"),
    output_type_id = c("0.5", "10", NA, NA, "low", "1"),
    value = c(10, 0.4, 11, 10, 0.2, 9)
  ))
}

one_type <- function(output_type) {
  x <- mixed_tbl()
  x[x$output_type == output_type, ]
}

pmf_tbl <- function() {
  as_model_out_tbl(data.frame(
    model_id = "team1-model",
    location = "US",
    output_type = "pmf",
    output_type_id = c("low", "moderate", "high"),
    value = c(0.2, 0.5, 0.3)
  ))
}

# Two models, two locations and two horizons. Each sample of `team1-model`
# is a trajectory across horizons for one location. Each sample of
# `team2-model` spans both locations as well.
sample_tbl <- function() {
  x <- expand.grid(
    location = c("US", "01"),
    horizon = 1:2,
    output_type_id = c("s1", "s2"),
    stringsAsFactors = FALSE
  )
  team1 <- x
  team1$model_id <- "team1-model"
  team1$output_type_id <- paste(team1$location, team1$output_type_id)
  team2 <- x
  team2$model_id <- "team2-model"
  tbl <- rbind(team1, team2)
  tbl$output_type <- "sample"
  tbl$value <- seq_len(nrow(tbl))
  as_model_out_tbl(tbl)
}

test_that("constructors return the output-type class vectors", {
  expect_class_only <- function(constructor, output_type, classes) {
    expect_equal(
      class(constructor(one_type(output_type))),
      c(classes, base_class)
    )
  }
  expect_class_only(as_model_out_quantile, "quantile", "quantile")
  expect_class_only(as_model_out_cdf, "cdf", "cdf")
  expect_class_only(as_model_out_mean, "mean", c("mean", "point"))
  expect_class_only(as_model_out_median, "median", c("median", "point"))
  expect_class_only(as_model_out_pmf, "pmf", c("nominal", "pmf"))
  expect_class_only(as_model_out_sample, "sample", c("marginal", "sample"))
})

test_that("an output_type_id_order makes a pmf ordinal", {
  order <- c("low", "moderate", "high")
  x <- as_model_out_pmf(pmf_tbl(), output_type_id_order = order)
  expect_equal(class(x), c("ordinal", "pmf", base_class))
  expect_equal(attr(x, "output_type_id_order"), order)
  expect_null(attr(as_model_out_pmf(pmf_tbl()), "output_type_id_order"))
})

test_that("an order may list categories the data does not hold", {
  order <- c("low", "moderate", "high", "very high")
  x <- as_model_out_pmf(pmf_tbl(), output_type_id_order = order)
  expect_equal(attr(x, "output_type_id_order"), order)
})

test_that("pmf output_type_id becomes a factor of its statistical type", {
  chr <- pmf_tbl()
  fct <- chr
  fct$output_type_id <- factor(fct$output_type_id)
  expect_identical(levels(fct$output_type_id), c("high", "low", "moderate"))
  ord <- chr
  ord$output_type_id <- factor(
    ord$output_type_id,
    levels = c("high", "low", "moderate"),
    ordered = TRUE
  )

  # An ordinal pmf is an ordered factor in `output_type_id_order`, whatever
  # the input type.
  order <- c("low", "moderate", "high", "very high")
  ordinal <- factor(
    c("low", "moderate", "high"),
    levels = order,
    ordered = TRUE
  )
  for (tbl in list(chr, fct, ord)) {
    expect_identical(
      as_model_out_pmf(tbl, output_type_id_order = order)$output_type_id,
      ordinal
    )
  }

  # A nominal pmf is an unordered factor. Input factor levels are kept.
  nominal <- factor(
    c("low", "moderate", "high"),
    levels = c("high", "low", "moderate")
  )
  for (tbl in list(chr, fct, ord)) {
    expect_identical(as_model_out_pmf(tbl)$output_type_id, nominal)
  }
})

test_that("a compound_taskid_set makes a sample joint", {
  tbl <- sample_tbl()
  tbl <- tbl[tbl$model_id == "team1-model", ]
  expect_no_message(
    x <- as_model_out_sample(tbl, compound_taskid_set = "location")
  )
  expect_equal(class(x), c("joint", "sample", base_class))
  expect_equal(attr(x, "compound_taskid_set"), "location")
  expect_null(attr(as_model_out_sample(sample_tbl()), "compound_taskid_set"))
})

test_that("a compound_taskid_set of every task ID gives a marginal sample", {
  # Each sample has rows for one location and one horizon.
  tbl <- sample_tbl()
  tbl$output_type_id <- paste(tbl$output_type_id, tbl$location, tbl$horizon)
  expect_no_message(
    x <- as_model_out_sample(
      tbl,
      compound_taskid_set = c("horizon", "location")
    )
  )
  expect_equal(class(x), c("marginal", "sample", base_class))
  expect_null(attr(x, "compound_taskid_set"))
})

test_that("coarser samples are reported when the sample is marginal", {
  # Each sample is a trajectory across horizons, so it spans several
  # compound modeling tasks of the full set.
  expect_snapshot(
    x <- as_model_out_sample(
      sample_tbl(),
      compound_taskid_set = c("horizon", "location")
    )
  )
  expect_equal(class(x), c("marginal", "sample", base_class))
})

test_that("an empty compound_taskid_set gives a joint sample", {
  # Each sample of team2-model spans every task ID value.
  tbl <- sample_tbl()
  tbl <- tbl[tbl$model_id == "team2-model", ]
  x <- as_model_out_sample(tbl, compound_taskid_set = character(0))
  expect_equal(class(x), c("joint", "sample", base_class))
  expect_equal(attr(x, "compound_taskid_set"), character(0))
})

test_that("converting a typed object replaces its subclass", {
  nominal <- as_model_out_pmf(pmf_tbl())
  ordinal <- as_model_out_pmf(
    nominal,
    output_type_id_order = c("low", "moderate", "high")
  )
  expect_equal(class(ordinal), c("ordinal", "pmf", base_class))
  expect_equal(
    class(as_model_out_pmf(ordinal)),
    c("nominal", "pmf", base_class)
  )
  expect_null(attr(as_model_out_pmf(ordinal), "output_type_id_order"))
})

test_that("the requested output type alone is returned without a warning", {
  x <- pmf_tbl()
  expect_no_warning(out <- as_model_out_pmf(x))
  expect_equal(nrow(out), 3L)
})

test_that("other output types are dropped with a warning", {
  expect_snapshot(x <- as_model_out_quantile(mixed_tbl()))
  expect_equal(nrow(x), 1L)
  expect_equal(x$output_type, "quantile")
})

test_that("an absent output type is an error", {
  expect_snapshot(as_model_out_cdf(pmf_tbl()), error = TRUE)
})

test_that("a dropped output type is named in the singular", {
  x <- mixed_tbl()
  x <- x[x$output_type %in% c("quantile", "cdf"), ]
  x <- as_model_out_tbl(rbind(x, x[x$output_type == "cdf", ]))
  expect_warning(
    as_model_out_quantile(x),
    "Dropped 2 rows of output type \"cdf\"",
    fixed = TRUE
  )
})

test_that("a model_out_tbl with no rows is an error", {
  x <- pmf_tbl()[0, ]
  expect_snapshot(as_model_out_pmf(x), error = TRUE)
})

test_that("input that is not a model_out_tbl is an error", {
  expect_snapshot(
    as_model_out_pmf(tibble::as_tibble(pmf_tbl())),
    error = TRUE
  )
})

test_that("quantile output_type_id is converted to numeric", {
  x <- as_model_out_quantile(one_type("quantile"))
  expect_identical(x$output_type_id, 0.5)
})

test_that("non-numeric quantile output_type_id is an error", {
  x <- one_type("quantile")
  x$output_type_id <- "q50"
  expect_snapshot(as_model_out_quantile(x), error = TRUE)
})

test_that("cdf output_type_id is left as it is", {
  x <- as_model_out_cdf(one_type("cdf"))
  expect_identical(x$output_type_id, "10")
})

test_that("non-character pmf output_type_id is an error", {
  x <- pmf_tbl()
  x$output_type_id <- 1:3
  expect_snapshot(as_model_out_pmf(x), error = TRUE)
})

test_that("pmf categories missing from output_type_id_order are an error", {
  expect_snapshot(
    as_model_out_pmf(pmf_tbl(), output_type_id_order = c("low", "high")),
    error = TRUE
  )
})

test_that("invalid set arguments are errors", {
  expect_snapshot(
    as_model_out_pmf(pmf_tbl(), output_type_id_order = 1:3),
    error = TRUE
  )
  expect_snapshot(
    as_model_out_pmf(pmf_tbl(), output_type_id_order = c("low", NA)),
    error = TRUE
  )
  expect_snapshot(
    as_model_out_sample(
      sample_tbl(),
      compound_taskid_set = c("location", "location")
    ),
    error = TRUE
  )
})

test_that("compound_taskid_set columns that are not task IDs are an error", {
  expect_snapshot(
    as_model_out_sample(sample_tbl(), compound_taskid_set = "age_group"),
    error = TRUE
  )
})

test_that("samples finer than compound_taskid_set are incomplete", {
  # team1-model draws each location separately, so its samples are finer
  # than a set that leaves location out.
  expect_snapshot(
    as_model_out_sample(sample_tbl(), compound_taskid_set = character(0)),
    error = TRUE
  )
})

test_that("a sample fixed on one of several joint task IDs is incomplete", {
  tbl <- sample_tbl()
  tbl <- tbl[tbl$model_id == "team1-model", ]
  # Each sample still varies across horizons but now has rows for one age group.
  tbl <- rbind(
    cbind(tbl, age_group = "0-17"),
    cbind(
      transform(tbl, output_type_id = paste(output_type_id, "adult")),
      age_group = "18+"
    )
  )
  tbl <- as_model_out_tbl(tbl)
  expect_snapshot(
    as_model_out_sample(tbl, compound_taskid_set = "location"),
    error = TRUE
  )
})

test_that("samples coarser than compound_taskid_set are valid", {
  tbl <- sample_tbl()
  tbl <- tbl[tbl$model_id == "team2-model", ]
  expect_snapshot(
    x <- as_model_out_sample(tbl, compound_taskid_set = "location")
  )
  expect_equal(class(x), c("joint", "sample", base_class))
})

test_that("dplyr verbs keep the subclass and its attributes", {
  skip_if_not_installed("dplyr")
  x <- as_model_out_pmf(
    pmf_tbl(),
    output_type_id_order = c("low", "moderate", "high")
  )
  out <- dplyr::filter(x, output_type_id != "high")
  expect_equal(class(out), class(x))
  expect_equal(attr(out, "output_type_id_order"), c("low", "moderate", "high"))
})

test_that("every constructor errors on input that is not a model_out_tbl", {
  tbl <- tibble::as_tibble(mixed_tbl())
  constructors <- list(
    as_model_out_quantile,
    as_model_out_cdf,
    as_model_out_mean,
    as_model_out_median,
    as_model_out_pmf,
    as_model_out_sample
  )
  for (constructor in constructors) {
    expect_error(constructor(tbl), class = "rlang_error", "<model_out_tbl>")
  }
})

test_that("a misspelled argument is an error", {
  expect_snapshot(
    as_model_out_pmf(pmf_tbl(), output_type_id_ordr = "low"),
    error = TRUE
  )
})

test_that("samples incomplete on different task IDs are reported together", {
  # Sample s1 spans both targets but one horizon; s2 spans both horizons but
  # one target.
  tbl <- as_model_out_tbl(data.frame(
    model_id = "team1-model",
    location = "US",
    horizon = c(1, 1, 1, 2),
    target = c("a", "b", "a", "a"),
    output_type = "sample",
    output_type_id = c("s1", "s1", "s2", "s2"),
    value = 1:4
  ))
  expect_snapshot(
    as_model_out_sample(tbl, compound_taskid_set = "location"),
    error = TRUE
  )
})

test_that("task ID columns that are NA in every sample row are not joint", {
  # `target_date` belongs to another modeling task, as in collected output.
  tbl <- sample_tbl()
  tbl$target_date <- as.Date(NA)
  expect_message(
    x <- as_model_out_sample(
      tbl,
      compound_taskid_set = c("location", "horizon")
    ),
    "6 samples were identified as coarser"
  )
  expect_equal(class(x), c("marginal", "sample", base_class))

  expect_message(
    x <- as_model_out_sample(tbl, compound_taskid_set = "location"),
    "2 samples were identified as coarser"
  )
  expect_equal(class(x), c("joint", "sample", base_class))
})

# Samples of two modeling tasks, as collected from a hub. Each modeling task
# has its own sample IDs, and each sample is drawn across horizons and the
# targets of its modeling task.
two_mt_samples <- function(targets_1, targets_2) {
  mt <- function(targets, ids) {
    expand.grid(
      model_id = "team1-model",
      location = "US",
      target = targets,
      horizon = 1:2,
      output_type = "sample",
      output_type_id = ids,
      stringsAsFactors = FALSE
    )
  }
  tbl <- rbind(mt(targets_1, c("s1", "s2")), mt(targets_2, c("s3", "s4")))
  tbl$value <- seq_len(nrow(tbl))
  as_model_out_tbl(tbl)
}

test_that("samples of modeling tasks with one target each are incomplete", {
  tbl <- two_mt_samples("hosp", "death")
  expect_snapshot(
    as_model_out_sample(tbl, compound_taskid_set = "location"),
    error = TRUE
  )
  x <- as_model_out_sample(tbl, compound_taskid_set = c("location", "target"))
  expect_equal(class(x), c("joint", "sample", base_class))
})

test_that("samples of modeling tasks with several targets each are incomplete", {
  # Each sample has rows for two of the four targets, so no sample has rows
  # for only one value of a joint task ID.
  tbl <- two_mt_samples(c("hosp", "ed"), c("death", "cases"))
  expect_snapshot(
    as_model_out_sample(tbl, compound_taskid_set = "location"),
    error = TRUE
  )
  expect_message(
    x <- as_model_out_sample(
      tbl,
      compound_taskid_set = c("location", "target")
    ),
    "4 samples were identified as coarser"
  )
  expect_equal(class(x), c("joint", "sample", base_class))
})

test_that("a sample missing some horizons is incomplete", {
  tbl <- as_model_out_tbl(data.frame(
    model_id = "team1-model",
    location = "US",
    horizon = c(1, 2, 3, 1, 2),
    output_type = "sample",
    output_type_id = c("s1", "s1", "s1", "s2", "s2"),
    value = 1:5
  ))
  expect_snapshot(
    as_model_out_sample(tbl, compound_taskid_set = "location"),
    error = TRUE
  )
})

test_that("no set is proposed when samples miss combinations of values", {
  # Each sample has rows for both horizons and both age groups, but not for
  # every combination of them.
  tbl <- as_model_out_tbl(data.frame(
    model_id = "team1-model",
    location = "US",
    horizon = c(1, 2, 1, 2),
    age_group = c("0-17", "18+", "18+", "0-17"),
    output_type = "sample",
    output_type_id = c("s1", "s1", "s2", "s2"),
    value = 1:4
  ))
  expect_snapshot(
    as_model_out_sample(tbl, compound_taskid_set = "location"),
    error = TRUE
  )
})

test_that("incomplete samples of at most five models are listed", {
  one_model <- function(model_id) {
    data.frame(
      model_id = model_id,
      location = "US",
      horizon = c(1, 2, 1, 2),
      age_group = c("0-17", "18+", "18+", "0-17"),
      output_type = "sample",
      output_type_id = c("s1", "s1", "s2", "s2"),
      value = 1:4
    )
  }
  tbl <- as_model_out_tbl(do.call(
    rbind,
    lapply(paste0("team", 1:6, "-model"), one_model)
  ))
  expect_snapshot(
    as_model_out_sample(tbl, compound_taskid_set = "location"),
    error = TRUE
  )
})
