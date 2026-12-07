# `tbl_sum()` methods return the lines that pillar prints as the header above
# the rows of a `model_out_tbl`. pillar's `tbl_format_header()` prints each
# named element as a `# name: value` line. The `model_out_tbl` method builds
# the lines every object has. Each output-type subclass method names the
# subclass in the first line and adds its own lines after them.

#' @importFrom tibble tbl_sum
#' @export
tbl_sum.model_out_tbl <- function(x, ...) {
  header <- NextMethod()
  names(header)[1L] <- "A model_out_tbl"
  drop_empty_lines(c(
    header[1L],
    "Output types" = if ("output_type" %in% names(x)) {
      first_values(x[["output_type"]])
    },
    "Models" = if ("model_id" %in% names(x)) first_values(x[["model_id"]]),
    "Task IDs" = toString(subset_task_id_names(names(x))),
    header[-1L]
  ))
}

#' @export
tbl_sum.quantile <- function(x, ...) {
  model_out_subclass_sum(NextMethod(), "A quantile")
}

#' @export
tbl_sum.cdf <- function(x, ...) {
  model_out_subclass_sum(NextMethod(), "A cdf")
}

#' @export
tbl_sum.mean <- function(x, ...) {
  model_out_subclass_sum(NextMethod(), "A mean")
}

#' @export
tbl_sum.median <- function(x, ...) {
  model_out_subclass_sum(NextMethod(), "A median")
}

#' @export
tbl_sum.nominal <- function(x, ...) {
  model_out_subclass_sum(NextMethod(), "A nominal pmf")
}

#' @export
tbl_sum.ordinal <- function(x, ...) {
  model_out_subclass_sum(
    NextMethod(),
    "An ordinal pmf",
    output_type_id_order = toString(attr(x, "output_type_id_order"))
  )
}

#' @export
tbl_sum.marginal <- function(x, ...) {
  task_ids <- subset_task_id_names(names(x))
  model_out_subclass_sum(
    NextMethod(),
    "A marginal sample",
    "Compound modeling tasks" = n_compound_tasks(x, task_ids)
  )
}

#' @export
tbl_sum.joint <- function(x, ...) {
  task_ids <- subset_task_id_names(names(x))
  compound_taskid_set <- attr(x, "compound_taskid_set")
  # Note that a modified object can lack a column its set names, for example
  # after `dplyr::select()`, or lack the attribute. The `joint_across` and
  # compound modeling task lines then leave them out, so the header still
  # prints.
  present <- intersect(as.character(compound_taskid_set), task_ids)
  model_out_subclass_sum(
    NextMethod(),
    "A joint sample",
    compound_taskid_set = toString(compound_taskid_set),
    joint_across = toString(get_joint_across(present, task_ids)),
    "Compound modeling tasks" = n_compound_tasks(x, present)
  )
}

#' Build the header of an output-type subclass
#'
#' @param header The header of the `model_out_tbl` the subclass extends, as
#'   returned by `NextMethod()`.
#' @param subclass The statistical type, where there is one, and the output
#'   type, with an article, such as `"An ordinal pmf"`. It goes before
#'   `model_out_tbl` in the first line, in place of the article there, and
#'   the line listing output types is left out.
#' @param ... Header lines specific to the subclass, as named character
#'   strings. They follow the lines that every `model_out_tbl` has.
#' @noRd
model_out_subclass_sum <- function(header, subclass, ...) {
  header <- header[names(header) != "Output types"]
  names(header)[1L] <- paste(subclass, "model_out_tbl")
  drop_empty_lines(c(header, ...))
}

#' Leave out header lines with no value
#'
#' A value is empty when a modified object has lost the column or attribute it
#' comes from, or when there are no task ID columns.
#' @noRd
drop_empty_lines <- function(header) {
  header[nzchar(header)]
}

#' Count the distinct values of a column, followed by the first few of them
#'
#' For example `"[4] a, b, c, ..."`, with an ellipsis character.
#' @noRd
first_values <- function(x, n = 3L) {
  values <- as.character(vctrs::vec_unique(x))
  shown <- toString(utils::head(values, n))
  if (length(values) > n) {
    shown <- paste0(shown, ", ", cli::symbol$ellipsis)
  }
  paste0("[", length(values), "] ", shown)
}

#' Count compound modeling tasks
#'
#' A compound modeling task is the rows with the same `compound_taskid_set`
#' values, whichever model submitted them. In marginal sample output, the set
#' is every task ID.
#' @noRd
n_compound_tasks <- function(x, compound_taskid_set) {
  format(vctrs::vec_unique_count(x[compound_taskid_set]))
}
