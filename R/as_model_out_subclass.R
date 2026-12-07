#' Convert a `model_out_tbl` to an output-type subclass
#'
#' Each constructor keeps the rows of one output type in a `model_out_tbl`
#' and returns them as a subclass of `model_out_tbl`. Functions in other
#' packages, for example for plotting, ensembling or scoring, can then
#' dispatch on the output type, and for pmf and sample output on the
#' statistical type.
#'
#' Each constructor returns an object with the subclasses below, followed by
#' the classes of a `model_out_tbl` (`"model_out_tbl"`, `"tbl_df"`, `"tbl"`
#' and `"data.frame"`).
#'
#' | Constructor | Subclasses |
#' |---|---|
#' | `as_model_out_quantile()` | `"quantile"` |
#' | `as_model_out_cdf()` | `"cdf"` |
#' | `as_model_out_mean()` | `"mean"`, `"point"` |
#' | `as_model_out_median()` | `"median"`, `"point"` |
#' | `as_model_out_pmf()` | `"nominal"`, `"pmf"` |
#' | `as_model_out_pmf()` with `output_type_id_order` | `"ordinal"`, `"pmf"` |
#' | `as_model_out_sample()` | `"marginal"`, `"sample"` |
#' | `as_model_out_sample()` with `compound_taskid_set` | `"joint"`, `"sample"` |
#'
#' The class before `"pmf"` or `"sample"` is the statistical type. A pmf
#' prediction is for a nominal variable when its categories have no order,
#' such as variant names, and for an ordinal variable when they do, such as
#' `"low"`, `"moderate"` and `"high"`. In
#' sample output, each sample is identified by its `output_type_id`.
#' Sample output is marginal when each sample has rows for one combination of
#' all task ID values, and joint when each sample is a draw across the values of
#' one or more task IDs, such as a trajectory across horizons. Mean and median
#' share the class `"point"`, so functions can handle both point estimates the
#' same way.
#'
#' Rows of other output types are dropped with a warning. An error is thrown
#' if `model_out_tbl` has no rows of the requested output type.
#'
#' The constructors check structure only:
#' * the `output_type_id` of quantile output must be numeric or convertible
#'   to numeric, and is converted to numeric;
#' * the `output_type_id` of pmf output must be character or factor, and is
#'   converted to a factor: unordered for a nominal pmf, and ordered by
#'   `output_type_id_order` for an ordinal pmf;
#' * every `output_type_id` of an ordinal pmf must be listed in
#'   `output_type_id_order`;
#' * each sample in joint sample output must be complete, as described in the
#'   Joint samples section.
#'
#' Values (such as quantile levels or pmf probabilities) and the
#' completeness of other output types (such as every quantile level being
#' present) are not checked.
#'
#' @section Joint samples:
#' In joint sample output, each sample is a draw from a joint distribution
#' across the values of some task IDs, for one combination of the values of
#' the other task IDs. `compound_taskid_set` lists the task IDs whose values
#' are fixed. For example, take task IDs
#' `location` and `horizon`, and `compound_taskid_set = "location"`. The rows
#' for one location form a compound modeling task (see
#' [compound modeling tasks](
#' https://docs.hubverse.io/en/latest/user-guide/sample-output-type.html#compound-modeling-tasks
#' )). `horizon` is not in the set, so it is a joint across task ID: each sample
#' is a trajectory, one possible path of the forecast across horizons for one
#' location. If a model's output for location `"US"` has rows for horizons 1 to
#' 4, each of that model's samples for `"US"` must have rows for all four
#' horizons, because downstream tools read each sample as one draw across them.
#' A sample with rows for horizons 1 and 2 only is incomplete. So are samples
#' drawn separately for each horizon, each with rows for one horizon only.
#'
#' The same holds for any `compound_taskid_set`. The rows with the same
#' `compound_taskid_set` values form a compound modeling task. The task IDs
#' not in the set are the joint across task IDs, and each sample must have
#' rows for every combination of their values in its model's rows of its
#' compound modeling task. Incomplete samples are an error, and the error
#' message proposes a `compound_taskid_set` under which every sample is
#' complete, where one exists.
#'
#' `compound_taskid_set` sets the finest compound modeling task that a sample
#' may cover, and a sample may also span several. In the example above, with
#' `compound_taskid_set = "location"`, a sample drawn across all locations is
#' coarser than the set, and is valid. Downstream tools typically use the
#' dependence structure that `compound_taskid_set` sets, so they treat the
#' rows of that sample for each location as a separate sample, and the
#' dependence across locations is dropped. A message reports how many samples
#' are coarser.
#'
#' A sample ID identifies a draw only within one round. Include the round ID
#' column in `compound_taskid_set` when `model_out_tbl` has rows for more than
#' one round. Without it, samples that reuse IDs across rounds are read as one
#' sample drawn across rounds.
#'
#' Some hubs have derived task IDs, whose values are computed from other task
#' IDs. For example, `target_end_date` is often `reference_date` plus
#' `horizon` weeks. A sample with rows for one `reference_date` and one
#' `horizon` therefore also has rows for only one `target_end_date`. So a
#' derived task ID belongs in `compound_taskid_set` when every task ID it is
#' derived from is in it. Take samples that each have rows for one
#' `reference_date`, `location` and `horizon`, and so for one
#' `target_end_date`. These samples are effectively marginal, so their set
#' must include `target_end_date`: `c("reference_date", "location",
#' "horizon", "target_end_date")`. If the set inadvertently leaves out
#' `target_end_date`, as `c("reference_date", "location", "horizon")` does,
#' the result is a joint object whose `joint_across` is `target_end_date`,
#' despite each sample having rows for only one `target_end_date`, so there
#' are no values of it for the sample to be drawn across. Joint scores or
#' other joint analyses of such an object can be meaningless or misleading.
#' The hub's documentation, such as its README, describes its derived task
#' IDs and the task IDs they are derived from.
#'
#' @section Model output in a hub and downstream:
#' In a hub, each entry of `model_tasks` in `tasks.json` has its own output
#' type settings, and model output is validated against each entry on its
#' own. Samples in different entries are independent.
#'
#' Downstream tools, such as those that plot, ensemble or score model output,
#' work on model output that may combine rows from several rounds and
#' `model_tasks` entries, each with its own settings. These tools assume the
#' rows are comparable: one `compound_taskid_set` for all sample output and one
#' `output_type_id_order` for all ordinal pmf output. Many also need these
#' settings to work with the data. Scoring, for example, needs the task IDs that
#' samples are joint across and the order of the categories for pmf
#' predictions of ordinal variables. The
#' constructors take these values as arguments and store them as attributes of
#' the object, so downstream tools can read them. The constructors check that
#' all the rows of the object are consistent with these settings, for sample
#' output as described in the Joint samples section.
#'
#' For ordinal pmf output, each category must mean the same thing in every
#' row. A forecast may leave out optional categories. But rounds or
#' `model_tasks` entries whose categories are defined differently, for
#' example where a round adds a category between existing ones or splits one,
#' are not comparable. Combined under one merged order, their scores change.
#' Convert and score such output separately.
#'
#' For example, a hub config has two `model_tasks` entries, one for target
#' `"wk inc flu hosp"` and one for target `"wk inc flu death"`. Each entry
#' has `compound_taskid_set` `["reference_date", "location"]`, so each sample
#' is a trajectory across horizons for one location and one target.
#' When model output for both targets is collected together, converting it
#' with the `model_tasks` entries' `compound_taskid_set`,
#' `c("reference_date", "location")`, errors. With that set, each sample is
#' expected to be joint across both targets, and no sample has rows for both.
#' With `"target"` added to the set,
#' `c("reference_date", "location", "target")`, the conversion succeeds,
#' because then each sample is only required to be joint across horizons.
#'
#' Construct the object from the data you plan to pass to downstream tools,
#' after any filtering or other changes. The constructors check the object when
#' it is created. A modified object keeps its class and attributes, for example
#' after `dplyr::filter()` or `dplyr::select()`, but its data is not checked
#' against them again. To check a modified object, call the constructor on it
#' again with the same `output_type_id_order` or `compound_taskid_set`.
#' Without them, the constructor returns a nominal pmf or marginal samples.
#'
#' @param model_out_tbl A `model_out_tbl` object, as returned by
#'   [as_model_out_tbl()]. Other objects are an error.
#' @param ... Not used by the methods in hubUtils.
#' @param output_type_id_order A character vector of the pmf categories, in
#'   order. Supply it for an ordinal pmf. Every category in the data must be
#'   listed. `output_type_id` is converted to an ordered factor with levels in
#'   this order, which must mean the same thing in every row (see Model output
#'   in a hub and downstream). The default, `NULL`, returns a nominal pmf, with
#'   `output_type_id` as an unordered factor.
#' @param compound_taskid_set A character vector of task ID column names. Supply
#'   it for joint sample output. The hub's configured `compound_taskid_set`
#'   is a good starting point. A coarser set, which lists fewer task IDs, can
#'   suit a subset of the output whose samples are drawn across more task
#'   IDs, for example to score that subset. The default, `NULL`, returns
#'   marginal sample output, as does a set that lists every task ID column.
#'   See the Joint samples section.
#'
#' @return An object of the output-type subclass, with only the rows of that
#'   output type. Ordinal pmf output has an attribute named
#'   `output_type_id_order` and joint sample output has an attribute named
#'   `compound_taskid_set`, storing the values of the corresponding arguments
#'   for use by downstream tools.
#' @seealso [as_model_out_tbl()] to create a `model_out_tbl`, and
#'   [get_joint_across()] for the task IDs that joint samples are drawn across.
#' @name as_model_out_subclass
#' @examples
#' model_out_tbl <- as_model_out_tbl(hub_con_output)
#' quantile <- as_model_out_quantile(model_out_tbl)
#' class(quantile)
#' # `output_type_id` is converted to numeric.
#' head(quantile$output_type_id)
#'
#' pmf <- as_model_out_tbl(data.frame(
#'   model_id = "team1-model",
#'   location = "US",
#'   output_type = "pmf",
#'   output_type_id = c("low", "moderate", "high"),
#'   value = c(0.2, 0.5, 0.3)
#' ))
#' # Without an order, a pmf is nominal.
#' class(as_model_out_pmf(pmf))
#' # With an order, a pmf is ordinal and stores the order.
#' ordinal <- as_model_out_pmf(
#'   pmf,
#'   output_type_id_order = c("low", "moderate", "high")
#' )
#' class(ordinal)
#' attr(ordinal, "output_type_id_order")
#'
#' sample <- expand.grid(
#'   model_id = "team1-model",
#'   location = c("US", "01"),
#'   horizon = 1:2,
#'   output_type = "sample",
#'   output_type_id = 1:2,
#'   stringsAsFactors = FALSE
#' )
#' # Number the samples of each location separately.
#' sample$output_type_id <- paste(sample$location, sample$output_type_id)
#' sample$value <- seq_len(nrow(sample))
#' sample <- as_model_out_tbl(sample)
#' # Without a compound_taskid_set, a sample is marginal.
#' class(as_model_out_sample(sample))
#' # With one, a sample is joint. Here each sample is a trajectory across
#' # horizons for one location.
#' joint <- as_model_out_sample(sample, compound_taskid_set = "location")
#' class(joint)
#' attr(joint, "compound_taskid_set")
NULL

#' @rdname as_model_out_subclass
#' @export
as_model_out_quantile <- function(model_out_tbl, ...) {
  UseMethod("as_model_out_quantile")
}

#' @rdname as_model_out_subclass
#' @export
as_model_out_quantile.model_out_tbl <- function(model_out_tbl, ...) {
  rlang::check_dots_empty()
  x <- keep_output_type(model_out_tbl, "quantile")
  x[["output_type_id"]] <- as_numeric_output_type_id(x[["output_type_id"]])
  new_model_out_subclass(x, "quantile")
}

#' @export
as_model_out_quantile.default <- function(model_out_tbl, ...) {
  abort_not_model_out_tbl(model_out_tbl)
}

#' @rdname as_model_out_subclass
#' @export
as_model_out_cdf <- function(model_out_tbl, ...) {
  UseMethod("as_model_out_cdf")
}

#' @rdname as_model_out_subclass
#' @export
as_model_out_cdf.model_out_tbl <- function(model_out_tbl, ...) {
  rlang::check_dots_empty()
  x <- keep_output_type(model_out_tbl, "cdf")
  new_model_out_subclass(x, "cdf")
}

#' @export
as_model_out_cdf.default <- function(model_out_tbl, ...) {
  abort_not_model_out_tbl(model_out_tbl)
}

#' @rdname as_model_out_subclass
#' @export
as_model_out_mean <- function(model_out_tbl, ...) {
  UseMethod("as_model_out_mean")
}

#' @rdname as_model_out_subclass
#' @export
as_model_out_mean.model_out_tbl <- function(model_out_tbl, ...) {
  rlang::check_dots_empty()
  x <- keep_output_type(model_out_tbl, "mean")
  new_model_out_subclass(x, c("mean", "point"))
}

#' @export
as_model_out_mean.default <- function(model_out_tbl, ...) {
  abort_not_model_out_tbl(model_out_tbl)
}

#' @rdname as_model_out_subclass
#' @export
as_model_out_median <- function(model_out_tbl, ...) {
  UseMethod("as_model_out_median")
}

#' @rdname as_model_out_subclass
#' @export
as_model_out_median.model_out_tbl <- function(model_out_tbl, ...) {
  rlang::check_dots_empty()
  x <- keep_output_type(model_out_tbl, "median")
  new_model_out_subclass(x, c("median", "point"))
}

#' @export
as_model_out_median.default <- function(model_out_tbl, ...) {
  abort_not_model_out_tbl(model_out_tbl)
}

#' @rdname as_model_out_subclass
#' @export
as_model_out_pmf <- function(model_out_tbl, ...) {
  UseMethod("as_model_out_pmf")
}

#' @rdname as_model_out_subclass
#' @export
as_model_out_pmf.model_out_tbl <- function(
  model_out_tbl,
  output_type_id_order = NULL,
  ...
) {
  rlang::check_dots_empty()
  x <- keep_output_type(model_out_tbl, "pmf")
  check_arg_type(
    x[["output_type_id"]],
    function(x) is.character(x) || is.factor(x),
    "a character or factor column",
    arg = "output_type_id"
  )

  if (is.null(output_type_id_order)) {
    x[["output_type_id"]] <- factor(x[["output_type_id"]], ordered = FALSE)
    return(new_model_out_subclass(x, c("nominal", "pmf")))
  }
  check_character_set(output_type_id_order)
  check_categories_listed(x[["output_type_id"]], output_type_id_order)
  x[["output_type_id"]] <- factor(
    x[["output_type_id"]],
    levels = output_type_id_order,
    ordered = TRUE
  )
  new_model_out_subclass(
    x,
    c("ordinal", "pmf"),
    output_type_id_order = output_type_id_order
  )
}

#' @export
as_model_out_pmf.default <- function(model_out_tbl, ...) {
  abort_not_model_out_tbl(model_out_tbl)
}

#' @rdname as_model_out_subclass
#' @export
as_model_out_sample <- function(model_out_tbl, ...) {
  UseMethod("as_model_out_sample")
}

#' @rdname as_model_out_subclass
#' @export
as_model_out_sample.model_out_tbl <- function(
  model_out_tbl,
  compound_taskid_set = NULL,
  ...
) {
  rlang::check_dots_empty()
  x <- keep_output_type(model_out_tbl, "sample")
  if (!is.null(compound_taskid_set)) {
    check_character_set(compound_taskid_set)
    task_id_cols <- subset_task_id_names(names(x))
    check_compound_taskid_cols(compound_taskid_set, task_id_cols)
    joint_across <- get_joint_across(compound_taskid_set, task_id_cols)
    # Collected model output has a column for every task ID in the hub. A
    # task ID that the config uses only in other `model_tasks` entries is
    # `NA` in every sample row, so no sample is drawn across it.
    unused <- vapply(x[joint_across], \(col) all(is.na(col)), logical(1))
    joint_across <- joint_across[!unused]
    # A set that lists every task ID leaves nothing for a sample to be
    # drawn across, so the sample is marginal.
    if (length(joint_across) > 0L) {
      check_samples_complete(x, compound_taskid_set, joint_across)
      return(new_model_out_subclass(
        x,
        c("joint", "sample"),
        compound_taskid_set = compound_taskid_set
      ))
    }
    inform_spanning_samples(
      x,
      compound_sample_ids(x, compound_taskid_set)$sample_id
    )
  }
  new_model_out_subclass(x, c("marginal", "sample"))
}

#' @export
as_model_out_sample.default <- function(model_out_tbl, ...) {
  abort_not_model_out_tbl(model_out_tbl)
}

# --- Unexported utilities ----

#' Subset a `model_out_tbl` to the rows of one output type
#'
#' Warns when rows of other output types are dropped, and errors when none
#' of `output_type` are present.
#' @noRd
keep_output_type <- function(
  model_out_tbl,
  output_type,
  call = rlang::caller_env()
) {
  if (nrow(model_out_tbl) == 0L) {
    cli::cli_abort(
      "{.arg model_out_tbl} has no rows, so no {.val {output_type}} output.",
      call = call
    )
  }
  # An object can keep the `model_out_tbl` class after losing a standard
  # column, for example through `dplyr::select()`.
  validate_model_out_tbl(model_out_tbl)

  output_types <- as.character(model_out_tbl[["output_type"]])
  keep <- output_types %in% output_type
  if (!any(keep)) {
    cli::cli_abort(
      c(
        "x" = "{.arg model_out_tbl} has no {.val {output_type}} output.",
        "i" = "Output types present: {.val {unique(output_types)}}."
      ),
      call = call
    )
  }

  if (!all(keep)) {
    # nolint next: object_usage_linter
    dropped <- unique(output_types[!keep])
    cli::cli_warn(
      "Dropped {sum(!keep)} row{?s} of output
       {cli::qty(length(dropped))}type{?s} {.val {dropped}}.",
      call = call
    )
    model_out_tbl <- model_out_tbl[keep, ]
  }
  model_out_tbl
}

#' Error for an input that is not a `model_out_tbl`
#'
#' The `default` method of every output-type constructor calls this.
#' @noRd
abort_not_model_out_tbl <- function(
  model_out_tbl,
  call = rlang::caller_env()
) {
  cli::cli_abort(
    c(
      "x" = "{.arg model_out_tbl} must be a {.cls model_out_tbl},
             not {.obj_type_friendly {model_out_tbl}}.",
      "i" = "Use {.fn as_model_out_tbl} to convert it."
    ),
    call = call
  )
}

#' Set the class of an output-type subclass and its attributes
#'
#' `classes` replace any classes in front of `model_out_tbl`, so converting
#' an object that already has an output-type subclass does not stack them.
#' `...` are the attributes the subclass carries, such as
#' `output_type_id_order`. The attributes in `subclass_attrs` are removed
#' first, so a subclass attribute must be listed there.
#' @noRd
new_model_out_subclass <- function(x, classes, ...) {
  base_class <- class(x)[seq(
    match("model_out_tbl", class(x)),
    length(class(x))
  )]
  attributes(x)[subclass_attrs] <- NULL
  attributes(x) <- c(attributes(x), list(...))
  class(x) <- c(classes, base_class)
  x
}

subclass_attrs <- c("output_type_id_order", "compound_taskid_set")

as_numeric_output_type_id <- function(
  output_type_id,
  call = rlang::caller_env()
) {
  if (is.numeric(output_type_id)) {
    return(output_type_id)
  }
  numeric_id <- suppressWarnings(as.numeric(as.character(output_type_id)))
  invalid <- !is.na(output_type_id) & is.na(numeric_id)
  if (any(invalid)) {
    # nolint next: object_usage_linter
    invalid_ids <- unique(output_type_id[invalid])
    cli::cli_abort(
      c(
        "x" = "The {.arg output_type_id} of quantile output must be numeric.",
        "!" = "{cli::qty(length(invalid_ids))}Value{?s} that cannot be
               converted: {.val {invalid_ids}}."
      ),
      call = call
    )
  }
  numeric_id
}

#' Check that an argument holds unique, non-missing column or category names
#'
#' Used for `output_type_id_order` and `compound_taskid_set`.
#' @noRd
check_character_set <- function(
  x,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  check_arg_type(x, is.character, "a character vector", arg = arg, call = call)
  if (anyNA(x)) {
    cli::cli_abort("{.arg {arg}} must not contain missing values.", call = call)
  }
  if (anyDuplicated(x) > 0L) {
    cli::cli_abort(
      "{.arg {arg}} must not contain duplicates: {.val {unique(x[duplicated(x)])}}.",
      call = call
    )
  }
}

check_categories_listed <- function(
  output_type_id,
  output_type_id_order,
  call = rlang::caller_env()
) {
  unlisted <- setdiff(as.character(output_type_id), output_type_id_order)
  if (length(unlisted) > 0L) {
    cli::cli_abort(
      c(
        "x" = "{.arg model_out_tbl} has pmf categor{?y/ies} not listed in
               {.arg output_type_id_order}: {.val {unlisted}}."
      ),
      call = call
    )
  }
}

check_compound_taskid_cols <- function(
  compound_taskid_set,
  task_id_cols,
  call = rlang::caller_env()
) {
  invalid <- setdiff(compound_taskid_set, task_id_cols)
  if (length(invalid) > 0L) {
    cli::cli_abort(
      c(
        "x" = "{.arg compound_taskid_set} names {cli::qty(length(invalid))}
               {?a column/columns} that {?is not a task ID column/are not
               task ID columns} of {.arg model_out_tbl}: {.val {invalid}}.",
        "i" = "Use only task ID columns of {.arg model_out_tbl}: {.val {task_id_cols}}."
      ),
      call = call
    )
  }
}

#' Check that every sample covers its compound modeling task
#'
#' A compound modeling task is the rows with the same `compound_taskid_set`
#' values, numbered `compound_idx` in the hubverse docs. Sample IDs are unique
#' only within one model's output, so samples are identified and checked
#' within each model's rows of a compound modeling task. Within those rows, the
#' rows with the same `output_type_id` value, the sample ID, form one sample.
#' Consumers of joint sample output read each sample as one draw of every
#' combination of `joint_across` values in its model's rows of its compound
#' modeling task, so each sample must have rows for all of them. Samples drawn
#' separately for each value of a `joint_across` task ID, each with rows for
#' one value only, are finer than the set and fail this too. A sample may span several compound
#' modeling tasks, which makes it coarser than the set. That is valid, and
#' each compound modeling task it spans is checked on its own.
#' `inform_spanning_samples()` reports how many such samples there are.
#'
#' On failure, the error can propose a new set: the existing
#' `compound_taskid_set` plus the `joint_across` task IDs that the
#' incomplete samples do not cover. The set is proposed only if every
#' sample is complete under it. If no `joint_across` task ID would be left,
#' the error suggests omitting the set instead.
#' @noRd
check_samples_complete <- function(
  x,
  compound_taskid_set,
  joint_across,
  call = rlang::caller_env()
) {
  incomplete <- incomplete_samples(x, compound_taskid_set, joint_across)
  if (!any(incomplete$rows)) {
    inform_spanning_samples(x, incomplete$sample_id)
    return(invisible(NULL))
  }

  incomplete_rows <- incomplete$rows
  # nolint next: object_usage_linter
  sample_labels <- unique(paste0(
    x[["model_id"]][incomplete_rows],
    ": ",
    x[["output_type_id"]][incomplete_rows]
  ))
  uncovered <- uncovered_task_ids(x, joint_across, incomplete)
  # nolint next: object_usage_linter
  n_incomplete <- length(sample_labels)
  expected <- "Samples are expected to be joint across task
               {cli::qty(length(joint_across))}ID{?s}
               {.val {joint_across}}, but {n_incomplete} incomplete
               sample{?s} {?does/do} not have rows for every"
  in_data <- "in the data for the same {.field model_id} and
              {.arg compound_taskid_set} values, as required."
  problem <- if (length(uncovered) > 0L) {
    c("x" = paste(expected, "{.or {.val {uncovered}}} value", in_data))
  } else {
    c(
      "x" = paste(
        expected,
        "combination of {cli::qty(length(joint_across))}{?its/their}
         values",
        in_data
      )
    )
  }
  fix <- fix_bullet(x, compound_taskid_set, joint_across, uncovered)
  cli::cli_abort(
    c(
      problem,
      fix,
      "i" = "If {.arg model_out_tbl} combines {.field model_tasks} entries or
             rounds whose samples are drawn differently, consider converting
             each separately.",
      if (is.null(fix)) incomplete_sample_bullets(x, incomplete_rows),
      "i" = "See the {.href [sample output type docs]({sample_docs_url})}."
    ),
    call = call
  )
}

sample_docs_url <-
  "https://docs.hubverse.io/en/latest/user-guide/sample-output-type.html"

#' Report how many samples are coarser than the set
#'
#' A coarser sample spans several compound modeling tasks.
#'
#' Downstream tools read the rows of such a sample in each compound modeling
#' task as a separate sample, so its dependence across them is not used.
#' @noRd
inform_spanning_samples <- function(x, sample_id) {
  first_rows <- !duplicated(sample_id)
  draw_id <- vctrs::vec_group_id(
    x[first_rows, c("model_id", "output_type_id")]
  )
  # nolint next: object_usage_linter
  n_spanning <- sum(tabulate(draw_id) > 1L)
  if (n_spanning > 0L) {
    cli::cli_inform(c(
      "i" = "{n_spanning} sample{?s} {?was/were} identified as coarser than
             {.arg compound_taskid_set}. Downstream tools treat {?it/each} as
             separate samples, one for each compound modeling task it spans.",
      "i" = "See the {.href [sample output type docs]({sample_docs_url})}."
    ))
  }
  invisible(NULL)
}

#' Number each model's compound modeling tasks and the samples within them
#'
#' `model_compound_idx` identifies one model's rows of one compound modeling
#' task. `sample_id` identifies a sample within those rows, so a coarser
#' sample has one `sample_id` in each compound modeling task it spans.
#' @noRd
compound_sample_ids <- function(x, compound_taskid_set) {
  model_compound_idx <- vctrs::vec_group_id(
    x[c("model_id", compound_taskid_set)]
  )
  sample_id <- vctrs::vec_group_id(
    vctrs::data_frame(
      model_compound_idx = model_compound_idx,
      id = x[["output_type_id"]]
    )
  )
  list(model_compound_idx = model_compound_idx, sample_id = sample_id)
}

#' Find the samples that do not cover their compound modeling task
#'
#' Returns `rows`, a logical vector marking the first row of each incomplete
#' sample in each compound modeling task, with the ids `model_compound_idx` and
#' `sample_id` and the per-sample flags `incomplete` that
#' `uncovered_task_ids()` reuses.
#' @noRd
incomplete_samples <- function(x, compound_taskid_set, joint_across) {
  ids <- compound_sample_ids(x, compound_taskid_set)
  model_compound_idx <- ids$model_compound_idx
  sample_id <- ids$sample_id
  incomplete <- fewer_values(
    model_compound_idx,
    sample_id,
    vctrs::vec_group_id(x[joint_across])
  )
  first_rows <- !duplicated(sample_id)
  list(
    rows = first_rows & incomplete[sample_id],
    model_compound_idx = model_compound_idx,
    sample_id = sample_id,
    incomplete = incomplete
  )
}

#' Flag samples with fewer distinct values than their model's rows of their
#' compound modeling task
#'
#' `value_id` identifies each row's value, or combination of values. A
#' sample's values are a subset of those of its model's rows of its compound
#' modeling task, so fewer distinct values means some are missing.
#' @noRd
fewer_values <- function(model_compound_idx, sample_id, value_id) {
  sample_model_compound_idx <- model_compound_idx[!duplicated(sample_id)]
  sample_value <- !duplicated(
    vctrs::vec_group_id(vctrs::data_frame(sample = sample_id, value = value_id))
  )
  n_sample <- tabulate(
    sample_id[sample_value],
    nbins = length(sample_model_compound_idx)
  )
  compound_value <- !duplicated(vctrs::vec_group_id(
    vctrs::data_frame(model_compound_idx = model_compound_idx, value = value_id)
  ))
  n_compound <- tabulate(
    model_compound_idx[compound_value],
    nbins = max(model_compound_idx)
  )
  n_sample < n_compound[sample_model_compound_idx]
}

#' Find the `joint_across` task IDs that incomplete samples lack values of
#' @noRd
uncovered_task_ids <- function(x, joint_across, incomplete) {
  uncovered <- vapply(
    x[joint_across],
    function(col) {
      fewer <- fewer_values(
        incomplete$model_compound_idx,
        incomplete$sample_id,
        vctrs::vec_group_id(col)
      )
      any(fewer & incomplete$incomplete)
    },
    logical(1)
  )
  joint_across[uncovered]
}

#' Propose the `compound_taskid_set` that fixes incomplete samples
#'
#' Adds the `uncovered` task IDs to the set and checks the samples again.
#' Runs only when the check has failed.
#' @return A named character vector of one `cli` bullet, or `NULL` when
#'   adding the task IDs does not make the samples complete.
#' @noRd
fix_bullet <- function(x, compound_taskid_set, joint_across, uncovered) {
  if (length(uncovered) == 0L) {
    return(NULL)
  }
  remaining <- setdiff(joint_across, uncovered)
  if (length(remaining) == 0L) {
    return(c(
      "i" = "If the samples are not meant to be joint, omit
             {.arg compound_taskid_set} to get marginal sample output."
    ))
  }
  proposed <- c(compound_taskid_set, uncovered)
  if (any(incomplete_samples(x, proposed, remaining)$rows)) {
    return(NULL)
  }
  # nolint next: object_usage_linter
  proposed_code <- paste(deparse(proposed, width.cutoff = 500L), collapse = "")
  c(
    "i" = escape_braces(cli::format_inline(
      "With {.code compound_taskid_set = {proposed_code}}, every sample is
       complete."
    ))
  )
}

#' List the incomplete samples by model, as error bullets
#'
#' Shows the sample IDs of at most five models, and at most five IDs of each.
#' @noRd
incomplete_sample_bullets <- function(x, rows) {
  model_ids <- x[["model_id"]][rows]
  by_model <- split(
    x[["output_type_id"]][rows],
    factor(model_ids, levels = unique(model_ids))
  )
  # nolint next: object_usage_linter
  n_more <- length(by_model) - 5L
  bullets <- vapply(
    names(by_model)[seq_len(min(5L, length(by_model)))],
    function(model_id) {
      # nolint next: object_usage_linter
      sample_ids <- unique(by_model[[model_id]])
      escape_braces(cli::format_inline(
        "Incomplete samples of {.val {model_id}}:
         {.val {cli::cli_vec(sample_ids, list('vec-trunc' = 5))}}."
      ))
    },
    character(1),
    USE.NAMES = FALSE
  )
  names(bullets) <- rep("i", length(bullets))
  if (n_more > 0L) {
    bullets <- c(
      bullets,
      "i" = cli::format_inline(
        "Incomplete samples of {n_more} more model{?s} are not shown."
      )
    )
  }
  bullets
}

escape_braces <- function(x) {
  gsub("}", "}}", gsub("{", "{{", x, fixed = TRUE), fixed = TRUE)
}
