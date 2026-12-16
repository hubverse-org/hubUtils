# A modeling task of a round whose round IDs come from `origin_date`, with
# derived task ID `target_end_date`. `horizon = NULL` leaves `horizon` out.
discr_mt <- function(
  target = "inc hosp",
  horizon = 1L,
  location = "US",
  target_end_date = "2024-01-13",
  output_type = list(quantile = c(0.1, 0.5, 0.9))
) {
  task_ids <- list(
    origin_date = list(required = NULL, optional = "2024-01-06"),
    target = list(required = NULL, optional = target),
    horizon = list(required = NULL, optional = horizon),
    location = list(required = NULL, optional = location),
    target_end_date = list(required = NULL, optional = target_end_date)
  )
  task_ids <- purrr::discard(task_ids, \(x) is.null(x[["optional"]]))
  output_type <- purrr::imap(
    output_type,
    \(ids, type) {
      value <- list(type = "double", minimum = 0)
      if (type %in% c("pmf", "cdf")) {
        value[["maximum"]] <- 1
      }
      list(
        output_type_id = list(required = ids),
        is_required = TRUE,
        value = value
      )
    }
  )
  list(
    task_ids = task_ids,
    output_type = output_type,
    target_metadata = purrr::map(
      target,
      \(t) {
        list(
          target_id = t,
          target_name = t,
          target_units = "count",
          target_keys = list(target = t),
          target_type = "continuous",
          is_step_ahead = TRUE,
          time_unit = "week"
        )
      }
    )
  )
}

discr_config <- function(...) {
  as_config(list(
    schema_version = paste0(
      "https://raw.githubusercontent.com/hubverse-org/schemas/main/",
      "v6.0.0/tasks-schema.json"
    ),
    derived_task_ids = "target_end_date",
    rounds = list(list(
      round_id_from_variable = TRUE,
      round_id = "origin_date",
      model_tasks = list(...),
      submissions_due = list(relative_to = "origin_date", start = -6L, end = 0L)
    ))
  ))
}

discr <- function(...) {
  get_mt_discriminators(discr_config(...), round_id = "2024-01-06")
}

test_that("get_mt_discriminators works on the v6 test hub", {
  hub_path <- system.file("testhubs/v6/target_dir", package = "hubUtils")
  config_tasks <- read_config(hub_path)

  expect_identical(
    get_mt_discriminators(config_tasks, round_id = "2022-10-22"),
    list(
      columns = "target",
      lookup = tibble::tibble(
        target = c("flu_hosp_rate_cat", "flu_hosp_rate", "flu_hosp_inc"),
        mt_idx = 1:3
      ),
      single_column_key = TRUE,
      collisions = NULL
    )
  )
})

test_that("ties between equally small sets go to the first column", {
  # `target` and `output_type` each give one lookup row per modeling task.
  expect_identical(
    discr(
      discr_mt(target = "inc hosp"),
      discr_mt(target = "inc death", output_type = list(mean = NULL))
    )[["columns"]],
    "target"
  )
})

test_that("ties go to the set with the fewest lookup rows", {
  # `target` comes before `horizon`, but gives 4 lookup rows to its 2.
  out <- discr(
    discr_mt(target = c("inc hosp", "inc death"), horizon = 1L),
    discr_mt(target = c("inc case", "prev"), horizon = 2L)
  )
  expect_identical(out[["columns"]], "horizon")
  expect_identical(
    out[["lookup"]],
    tibble::tibble(horizon = 1:2, mt_idx = 1:2)
  )
})

test_that("multi-column keys are returned", {
  # Modeling tasks 1 and 2 differ only on `location`, 1 and 3 only on `target`.
  out <- discr(
    discr_mt(target = "inc hosp", location = "US"),
    discr_mt(target = "inc hosp", location = "01"),
    discr_mt(target = "inc death", location = "US")
  )
  expect_identical(
    out,
    list(
      columns = c("target", "location"),
      lookup = tibble::tibble(
        target = c("inc hosp", "inc hosp", "inc death"),
        location = c("US", "01", "US"),
        mt_idx = 1:3
      ),
      single_column_key = FALSE,
      collisions = NULL
    )
  )
})

test_that("lookup has a row for each combination of allowed values", {
  out <- discr(
    discr_mt(target = "inc hosp", location = c("US", "01")),
    discr_mt(target = "inc hosp", location = "02"),
    discr_mt(target = "inc death", location = "US")
  )
  expect_identical(
    out[["lookup"]],
    tibble::tibble(
      target = c("inc hosp", "inc hosp", "inc hosp", "inc death"),
      location = c("US", "01", "02", "US"),
      mt_idx = c(1L, 1L, 2L, 3L)
    )
  )
})

test_that("output_type and output_type_id can be the only discriminators", {
  # `output_type` gives 2 lookup rows, `output_type_id` 4.
  out <- discr(
    discr_mt(output_type = list(quantile = c(0.1, 0.5, 0.9))),
    discr_mt(output_type = list(mean = NULL))
  )
  expect_identical(out[["columns"]], "output_type")
  expect_identical(
    out[["lookup"]],
    tibble::tibble(output_type = c("quantile", "mean"), mt_idx = 1:2)
  )

  out <- discr(
    discr_mt(output_type = list(quantile = 0.5)),
    discr_mt(output_type = list(quantile = c(0.1, 0.9)))
  )
  expect_identical(
    out,
    list(
      columns = c("output_type", "output_type_id"),
      lookup = tibble::tibble(
        output_type = "quantile",
        output_type_id = c(0.5, 0.1, 0.9),
        mt_idx = c(1L, 2L, 2L)
      ),
      single_column_key = FALSE,
      collisions = NULL
    )
  )
})

test_that("output_type_id is compared within an output type", {
  # Both modeling tasks allow `quantile`, at different levels. One allows
  # `mean` and the other `median`, each with `output_type_id` `NA`. No pair of
  # `output_type` and `output_type_id` is allowed by both.
  out <- discr(
    discr_mt(output_type = list(quantile = 0.5, mean = NULL)),
    discr_mt(output_type = list(quantile = 0.9, median = NULL))
  )
  expect_identical(
    out[["lookup"]],
    tibble::tibble(
      output_type = c("quantile", "mean", "quantile", "median"),
      output_type_id = c(0.5, NA, 0.9, NA),
      mt_idx = c(1L, 1L, 2L, 2L)
    )
  )
  expect_null(out[["collisions"]])
})

test_that("lookup columns with mixed types across modeling tasks are character", {
  out <- discr(
    discr_mt(output_type = list(quantile = 0.5)),
    discr_mt(output_type = list(quantile = 0.9, pmf = "low"))
  )
  expect_identical(
    out[["lookup"]],
    tibble::tibble(
      output_type = c("quantile", "quantile", "pmf"),
      output_type_id = c("0.5", "0.9", "low"),
      mt_idx = c(1L, 2L, 2L)
    )
  )
})

test_that("numbers in a character lookup column are written in full", {
  out <- discr(
    discr_mt(output_type = list(cdf = c(0.5, 100000))),
    discr_mt(output_type = list(cdf = 200000L, pmf = "low"))
  )
  expect_identical(
    out[["lookup"]],
    tibble::tibble(
      output_type = c("cdf", "cdf", "cdf", "pmf"),
      output_type_id = c("0.5", "100000", "200000", "low"),
      mt_idx = c(1L, 1L, 2L, 2L)
    )
  )
})

test_that("numbers are written in full next to character values in one modeling task", {
  out <- discr(
    discr_mt(output_type = list(cdf = c(0.5, 100000), pmf = "low")),
    discr_mt(output_type = list(cdf = 200000L))
  )
  expect_identical(
    out[["lookup"]],
    tibble::tibble(
      output_type = c("cdf", "cdf", "pmf", "cdf"),
      output_type_id = c("0.5", "100000", "low", "200000"),
      mt_idx = c(1L, 1L, 1L, 2L)
    )
  )
})

test_that("a task ID a modeling task does not use is distinguished by NA", {
  out <- discr(
    discr_mt(horizon = 1:2),
    discr_mt(horizon = NULL)
  )
  expect_identical(out[["columns"]], "horizon")
  expect_identical(
    out[["lookup"]],
    tibble::tibble(horizon = c(1L, 2L, NA), mt_idx = c(1L, 1L, 2L))
  )
})

test_that("modeling tasks that both allow NA are not distinguished by it", {
  out <- discr(
    discr_mt(output_type = list(mean = NULL)),
    discr_mt(output_type = list(median = NULL))
  )
  expect_identical(out[["columns"]], "output_type")
})

test_that("derived task IDs do not distinguish modeling tasks", {
  config_tasks <- discr_config(
    discr_mt(target_end_date = "2024-01-13"),
    discr_mt(target_end_date = "2024-01-20")
  )
  # Derived task IDs read from the config.
  out <- get_mt_discriminators(config_tasks, round_id = "2024-01-06")
  expect_identical(
    out[["collisions"]],
    tibble::tibble(mt_idx_x = 1L, mt_idx_y = 2L)
  )
  # Explicitly no derived task IDs.
  out <- get_mt_discriminators(
    config_tasks,
    round_id = "2024-01-06",
    derived_task_ids = NULL
  )
  expect_identical(out[["columns"]], "target_end_date")
})

test_that("collisions are reported, not raised", {
  out <- discr(
    discr_mt(target = "inc hosp"),
    discr_mt(target = "inc death"),
    discr_mt(target = c("inc hosp", "inc case"))
  )
  expect_identical(
    out,
    list(
      columns = NULL,
      lookup = NULL,
      single_column_key = NULL,
      collisions = tibble::tibble(mt_idx_x = 1L, mt_idx_y = 3L)
    )
  )
})

test_that("a number is the same value as an integer and as a double", {
  # The `0.5` makes the second modeling task's cdf thresholds doubles.
  out <- discr(
    discr_mt(output_type = list(cdf = 100000L)),
    discr_mt(output_type = list(cdf = c(0.5, 100000)))
  )
  expect_null(out[["columns"]])
  expect_identical(
    out[["collisions"]],
    tibble::tibble(mt_idx_x = 1L, mt_idx_y = 2L)
  )
})

test_that("a round with one modeling task needs no columns", {
  expect_identical(
    discr(discr_mt()),
    list(
      columns = character(0),
      lookup = tibble::tibble(mt_idx = 1L),
      single_column_key = FALSE,
      collisions = NULL
    )
  )
})

test_that("get_mt_discriminators errors on invalid input", {
  config_tasks <- discr_config(discr_mt())
  expect_snapshot(
    get_mt_discriminators(config_tasks, round_id = "2024-01-13"),
    error = TRUE
  )
  expect_snapshot(
    get_mt_discriminators(mtcars, round_id = "2024-01-06"),
    error = TRUE
  )
  expect_snapshot(
    get_mt_discriminators(
      config_tasks,
      round_id = "2024-01-06",
      derived_task_ids = 1L
    ),
    error = TRUE
  )
  expect_snapshot(
    get_mt_discriminators(
      config_tasks,
      round_id = "2024-01-06",
      derived_task_ids = "foo"
    )[["columns"]]
  )
})
