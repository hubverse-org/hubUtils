#' Get the task IDs that samples are joint across
#'
#' Returns the task IDs in `task_ids` that are not in `compound_taskid_set`.
#' In joint sample output, each sample is a draw across the values of these
#' task IDs, for example a trajectory across horizons. scoringutils takes them
#' as the `joint_across` argument of `as_forecast_multivariate_sample()`.
#'
#' @param compound_taskid_set A character vector of task IDs that comprise
#'   the compound task ID set. See the Joint samples section of
#'   [as_model_out_sample()] for derived task IDs, such as `target_end_date`.
#' @param task_ids A character vector of all task IDs, such as the task ID
#'   columns of model output or the task IDs of a round in a hub config.
#' @param call The execution environment of the function to name in error
#'   messages. By default, messages name this function. Supply another
#'   environment, such as a wrapper function's environment, to name that
#'   function instead.
#'
#' @return A character vector of task IDs, in the order of `task_ids`. It is
#'   empty when `compound_taskid_set` lists every task ID, which describes
#'   marginal samples.
#' @seealso [as_model_out_sample()] to convert sample output to a marginal or
#'   joint sample object.
#' @export
#'
#' @examples
#' # Each sample is a trajectory across horizons for one location.
#' get_joint_across(
#'   compound_taskid_set = "location",
#'   task_ids = c("location", "horizon")
#' )
get_joint_across <- function(
  compound_taskid_set,
  task_ids,
  call = rlang::current_env()
) {
  check_character_set(compound_taskid_set, call = call)
  check_character_set(task_ids, call = call)
  unknown <- setdiff(compound_taskid_set, task_ids)
  if (length(unknown) > 0L) {
    cli::cli_abort(
      "{.arg compound_taskid_set} names {cli::qty(length(unknown))}
       {?a task ID/task IDs} not in {.arg task_ids}: {.val {unknown}}.",
      call = call
    )
  }
  setdiff(task_ids, compound_taskid_set)
}
