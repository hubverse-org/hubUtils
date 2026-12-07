# Get the task IDs that samples are joint across

Returns the task IDs in `task_ids` that are not in
`compound_taskid_set`. In joint sample output, each sample is a draw
across the values of these task IDs, for example a trajectory across
horizons. scoringutils takes them as the `joint_across` argument of
`as_forecast_multivariate_sample()`.

## Usage

``` r
get_joint_across(compound_taskid_set, task_ids, call = rlang::current_env())
```

## Arguments

- compound_taskid_set:

  A character vector of task IDs that comprise the compound task ID set.
  See the Joint samples section of
  [`as_model_out_sample()`](https://hubverse-org.github.io/hubUtils/dev/reference/as_model_out_subclass.md)
  for derived task IDs, such as `target_end_date`.

- task_ids:

  A character vector of all task IDs, such as the task ID columns of
  model output or the task IDs of a round in a hub config.

- call:

  The execution environment of the function to name in error messages.
  By default, messages name this function. Supply another environment,
  such as a wrapper function's environment, to name that function
  instead.

## Value

A character vector of task IDs, in the order of `task_ids`. It is empty
when `compound_taskid_set` lists every task ID, which describes marginal
samples.

## See also

[`as_model_out_sample()`](https://hubverse-org.github.io/hubUtils/dev/reference/as_model_out_subclass.md)
to convert sample output to a marginal or joint sample object.

## Examples

``` r
# Each sample is a trajectory across horizons for one location.
get_joint_across(
  compound_taskid_set = "location",
  task_ids = c("location", "horizon")
)
#> [1] "horizon"
```
