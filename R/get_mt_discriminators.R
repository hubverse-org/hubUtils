#' Get the columns that distinguish a round's modeling tasks
#'
#' Collects, from a `tasks.json` config alone, what is needed to match rows of
#' model output to the modeling tasks of a round: the columns that distinguish
#' the modeling tasks, and the values each modeling task allows in them.
#'
#' Modeling tasks are compared along dimensions: each task ID, `output_type`,
#' and `output_type_id` paired with its `output_type`. Two modeling tasks are
#' distinguished by a dimension when they allow no value of it in common. For
#' example, in a round where one modeling task only allows `target`
#' `"wk inc flu hosp"` and another only allows `"wk flu hosp rate category"`,
#' `target` distinguishes them. A row of model output with `target`
#' `"wk inc flu hosp"` belongs to the first modeling task, and a row with
#' `"wk flu hosp rate category"` belongs to the second.
#'
#' The `output_type_id` dimension distinguishes two modeling tasks when they
#' allow no pair of `output_type` and `output_type_id` in common.
#'
#' A task ID a modeling task does not use, and every derived task ID, is
#' compared as allowing only `NA`. So is `output_type_id` under `mean`,
#' `median` and `sample`, for which the config lists no values. Two modeling
#' tasks that both allow `NA` in a dimension are not distinguished by it.
#'
#' @inheritParams get_round_value_sets_config
#' @param derived_task_ids Character vector of derived task ID names. They are
#' read from `config_tasks` by default. Derived task IDs never distinguish
#' modeling tasks.
#'
#' @details
#' The result depends on the round:
#' * One modeling task: nothing to distinguish, so `columns` is `character(0)`.
#' * Two or more modeling tasks: `columns` gives the columns of the fewest
#'   dimensions that together distinguish every pair of modeling tasks. Each
#'   pair needs only one of these dimensions to distinguish it, and different
#'   pairs can be distinguished by different dimensions.
#' * Two modeling tasks that no dimension distinguishes: `collisions` lists
#'   every such pair, and the other elements are `NULL`. A valid config cannot
#'   have such a pair.
#'
#' Sometimes more than one choice of dimensions would work. For example, in a
#' round where one modeling task only allows `target` `"wk inc flu hosp"` with
#' `quantile` output, and another only allows `"wk flu hosp rate category"` with
#' `pmf` output, both `target` and `output_type` distinguish them. Each gives 2
#' rows in `lookup`, and `target` is returned because task IDs come first. If
#' the first modeling task also allowed `"wk inc flu death"`, `target` would
#' give 3 rows, so `output_type` would be returned instead. In general, among
#' the choices with the fewest dimensions, the one giving the fewest rows in
#' `lookup` is returned. Where that is tied, the one whose dimensions come
#' first is returned: task IDs in config order, then `output_type`, then
#' `output_type_id`.
#'
#' @return A list with elements:
#' - `columns`: a character vector of the columns that distinguish the round's
#'   modeling tasks. The `output_type_id` dimension gives two columns,
#'   `output_type` and `output_type_id`. `character(0)` for a round with one
#'   modeling task. `NULL` when some modeling tasks cannot be distinguished.
#' - `lookup`: a tibble with a column for each of `columns` and an `mt_idx`
#'   column, the index of the modeling task in the round's `model_tasks`. It
#'   has a row for each unique combination of values of `columns` that a
#'   modeling task allows, with each `output_type_id` next to its
#'   `output_type`. `output_type_id` is character when the round has both
#'   numeric values, such as quantile levels, and character values, such as
#'   pmf categories. Numbers are then written in full, for example `"100000"`.
#'   Other columns keep the type the config gives them. `NULL` when `columns`
#'   is `NULL`.
#'
#'   Joining `lookup` to rows of model output on `columns` matches each row to
#'   its modeling task, with an exception for sample rows (see below). Rows of
#'   target data can be matched in the same way, where the target data has all
#'   of `columns`. The join reads only `columns`, so it assumes the data in the
#'   other columns is valid against the round's config, as it is once it has
#'   passed the hub's validation of submissions.
#'
#'   Where `columns` includes `output_type_id`, check that it has the same type
#'   in `lookup` and in the model output before joining. For example, quantile
#'   levels can be numeric in `lookup` but character in the model output.
#'
#'   Note that the config does not list sample IDs, so under `sample`,
#'   `output_type_id` is `NA` in `lookup`. It stands for any sample ID. Where
#'   `columns` includes `output_type_id`, sample rows are matched on the other
#'   columns of `columns`.
#' - `single_column_key`: `TRUE` when `columns` has one column, otherwise
#'   `FALSE`. `NULL` when `columns` is `NULL`.
#' - `collisions`: a tibble with a row for each pair of modeling tasks that no
#'   dimension distinguishes, and integer columns `mt_idx_x` and `mt_idx_y`,
#'   the indexes of the pair's two modeling tasks (see `mt_idx` in `lookup`).
#'   `NULL` when there are none.
#' @seealso [get_round_value_sets_config()] for the values each modeling task
#' in a round allows.
#' @export
#'
#' @examples
#' hub_path <- system.file("testhubs/v6/target_dir", package = "hubUtils")
#' config_tasks <- read_config(hub_path)
#' get_mt_discriminators(config_tasks, round_id = "2022-10-22")
get_mt_discriminators <- function(
  config_tasks,
  round_id,
  derived_task_ids = get_derived_task_ids_config(
    config_tasks,
    round_id,
    call = call
  ),
  call = rlang::current_env()
) {
  value_sets <- get_round_value_sets_config(
    config_tasks,
    round_id,
    derived_task_ids = derived_task_ids,
    call = call
  )
  n_mt <- length(value_sets)

  if (n_mt == 1L) {
    return(
      list(
        columns = character(0),
        lookup = tibble::tibble(mt_idx = 1L),
        single_column_key = FALSE,
        collisions = NULL
      )
    )
  }

  pairs <- utils::combn(n_mt, 2L, simplify = FALSE)
  # One row per pair of modeling tasks, one column per dimension: whether that
  # dimension distinguishes the pair.
  separates <- purrr::map(
    pairs,
    \(pair) {
      is_distinguishing_dim(value_sets[[pair[1L]]], value_sets[[pair[2L]]])
    }
  ) |>
    do.call(what = rbind)

  collides <- rowSums(separates) == 0L
  if (any(collides)) {
    return(
      list(
        columns = NULL,
        lookup = NULL,
        single_column_key = NULL,
        collisions = tibble::tibble(
          mt_idx_x = purrr::map_int(pairs[collides], 1L),
          mt_idx_y = purrr::map_int(pairs[collides], 2L)
        )
      )
    )
  }

  dims <- purrr::map(harmonise_output_type_ids(value_sets), build_mt_dims)
  chosen <- find_discriminating_dims(separates, dims)
  lookup <- build_mt_lookup(dims, chosen)
  columns <- setdiff(names(lookup), "mt_idx")
  list(
    columns = columns,
    lookup = lookup,
    single_column_key = length(columns) == 1L,
    collisions = NULL
  )
}

# Return, for each dimension, whether it distinguishes two modeling tasks.
# Note that `%in%` matches `NA` to `NA`, so two modeling tasks that both allow
# `NA` in a dimension are not distinguished by it.
is_distinguishing_dim <- function(x, y) {
  disjoint <- \(a, b) !any(a %in% b)
  x_ids <- x[["output_type_ids"]]
  y_ids <- y[["output_type_ids"]]
  shared <- intersect(names(x_ids), names(y_ids))
  c(
    purrr::map2_lgl(x[["task_ids"]], y[["task_ids"]], disjoint),
    output_type = length(shared) == 0L,
    output_type_id = all(
      purrr::map2_lgl(x_ids[shared], y_ids[shared], disjoint)
    )
  )
}

# `output_type_id` is one column in `lookup`, so when any of its values are
# character, its numeric values are converted to character too. Note that
# `as.character()` would write 100000 as `"1e+05"`, which does not match the
# `"100000"` in model output.
harmonise_output_type_ids <- function(value_sets) {
  ids <- purrr::map(value_sets, "output_type_ids")
  if (!is.character(unlist(ids))) {
    return(value_sets)
  }
  purrr::map(value_sets, \(mt) {
    mt[["output_type_ids"]] <- purrr::map_if(
      mt[["output_type_ids"]],
      is.numeric,
      \(x) {
        format(
          x,
          scientific = FALSE,
          digits = 15L,
          trim = TRUE,
          drop0trailing = TRUE
        )
      }
    )
    mt
  })
}

# Split a modeling task's value sets into dimensions: one per task ID,
# `output_type`, and `output_type_id` paired with its `output_type`. Each
# dimension is a tibble of the distinct values the modeling task allows.
build_mt_dims <- function(value_set) {
  output_type_ids <- value_set[["output_type_ids"]]
  task_ids <- purrr::imap(
    value_set[["task_ids"]],
    \(values, task_id) {
      tibble::as_tibble(rlang::set_names(list(unique(values)), task_id))
    }
  )
  c(
    task_ids,
    list(
      output_type = tibble::tibble(output_type = names(output_type_ids)),
      output_type_id = tibble::tibble(
        output_type = rep(names(output_type_ids), lengths(output_type_ids)),
        output_type_id = unlist(output_type_ids, use.names = FALSE)
      ) |>
        vctrs::vec_unique()
    )
  )
}

# Return the names of the smallest set of dimensions that distinguishes every
# pair, breaking ties by the number of lookup rows, then by dimension order.
# A set always exists, because the caller has already returned where some pair
# collides. The row count must match the rows `build_mt_lookup()` builds, so
# change the two together.
find_discriminating_dims <- function(separates, dims) {
  dim_names <- colnames(separates)
  for (k in seq_along(dim_names)) {
    candidates <- utils::combn(dim_names, k, simplify = FALSE)
    covers <- purrr::map_lgl(
      candidates,
      \(cols) all(rowSums(separates[, cols, drop = FALSE]) > 0L)
    )
    if (any(covers)) {
      candidates <- candidates[covers]
      n_rows <- purrr::map_dbl(
        candidates,
        \(cols) {
          sum(purrr::map_dbl(dims, \(mt) prod(purrr::map_int(mt[cols], nrow))))
        }
      )
      return(candidates[[which.min(n_rows)]])
    }
  }
}

# One row per combination of the values each modeling task allows in the
# chosen dimensions, with the modeling task's index.
build_mt_lookup <- function(dims, chosen) {
  purrr::imap(
    dims,
    \(mt, idx) {
      dfs <- unname(mt[chosen])
      rows <- expand.grid(
        purrr::map(dfs, \(df) seq_len(nrow(df))),
        KEEP.OUT.ATTRS = FALSE
      )
      vctrs::vec_cbind(
        !!!purrr::map2(dfs, rows, vctrs::vec_slice),
        mt_idx = idx
      )
    }
  ) |>
    purrr::list_rbind()
}
