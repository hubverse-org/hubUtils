# Convert a `model_out_tbl` to an output-type subclass

Each constructor keeps the rows of one output type in a `model_out_tbl`
and returns them as a subclass of `model_out_tbl`. Functions in other
packages, for example for plotting, ensembling or scoring, can then
dispatch on the output type, and for pmf and sample output on the
statistical type.

## Usage

``` r
as_model_out_quantile(model_out_tbl, ...)

# S3 method for class 'model_out_tbl'
as_model_out_quantile(model_out_tbl, ...)

as_model_out_cdf(model_out_tbl, ...)

# S3 method for class 'model_out_tbl'
as_model_out_cdf(model_out_tbl, ...)

as_model_out_mean(model_out_tbl, ...)

# S3 method for class 'model_out_tbl'
as_model_out_mean(model_out_tbl, ...)

as_model_out_median(model_out_tbl, ...)

# S3 method for class 'model_out_tbl'
as_model_out_median(model_out_tbl, ...)

as_model_out_pmf(model_out_tbl, ...)

# S3 method for class 'model_out_tbl'
as_model_out_pmf(model_out_tbl, output_type_id_order = NULL, ...)

as_model_out_sample(model_out_tbl, ...)

# S3 method for class 'model_out_tbl'
as_model_out_sample(model_out_tbl, compound_taskid_set = NULL, ...)
```

## Arguments

- model_out_tbl:

  A `model_out_tbl` object, as returned by
  [`as_model_out_tbl()`](https://hubverse-org.github.io/hubUtils/dev/reference/as_model_out_tbl.md).
  Other objects are an error.

- ...:

  Not used by the methods in hubUtils.

- output_type_id_order:

  A character vector of the pmf categories, in order. Supply it for an
  ordinal pmf. Every category in the data must be listed.
  `output_type_id` is converted to an ordered factor with levels in this
  order, which must mean the same thing in every row (see Model output
  in a hub and downstream). The default, `NULL`, returns a nominal pmf,
  with `output_type_id` as an unordered factor.

- compound_taskid_set:

  A character vector of task ID column names. Supply it for joint sample
  output. The hub's configured `compound_taskid_set` is a good starting
  point. A coarser set, which lists fewer task IDs, can suit a subset of
  the output whose samples are drawn across more task IDs, for example
  to score that subset. The default, `NULL`, returns marginal sample
  output, as does a set that lists every task ID column. See the Joint
  samples section.

## Value

An object of the output-type subclass, with only the rows of that output
type. Ordinal pmf output has an attribute named `output_type_id_order`
and joint sample output has an attribute named `compound_taskid_set`,
storing the values of the corresponding arguments for use by downstream
tools.

## Details

Each constructor returns an object with the subclasses below, followed
by the classes of a `model_out_tbl` (`"model_out_tbl"`, `"tbl_df"`,
`"tbl"` and `"data.frame"`).

|  |  |
|----|----|
| Constructor | Subclasses |
| `as_model_out_quantile()` | `"quantile"` |
| `as_model_out_cdf()` | `"cdf"` |
| `as_model_out_mean()` | `"mean"`, `"point"` |
| `as_model_out_median()` | `"median"`, `"point"` |
| `as_model_out_pmf()` | `"nominal"`, `"pmf"` |
| `as_model_out_pmf()` with `output_type_id_order` | `"ordinal"`, `"pmf"` |
| `as_model_out_sample()` | `"marginal"`, `"sample"` |
| `as_model_out_sample()` with `compound_taskid_set` | `"joint"`, `"sample"` |

The class before `"pmf"` or `"sample"` is the statistical type. A pmf
prediction is for a nominal variable when its categories have no order,
such as variant names, and for an ordinal variable when they do, such as
`"low"`, `"moderate"` and `"high"`. In sample output, each sample is
identified by its `output_type_id`. Sample output is marginal when each
sample has rows for one combination of all task ID values, and joint
when each sample is a draw across the values of one or more task IDs,
such as a trajectory across horizons. Mean and median share the class
`"point"`, so functions can handle both point estimates the same way.

Rows of other output types are dropped with a warning. An error is
thrown if `model_out_tbl` has no rows of the requested output type.

The constructors check structure only:

- the `output_type_id` of quantile output must be numeric or convertible
  to numeric, and is converted to numeric;

- the `output_type_id` of pmf output must be character or factor, and is
  converted to a factor: unordered for a nominal pmf, and ordered by
  `output_type_id_order` for an ordinal pmf;

- every `output_type_id` of an ordinal pmf must be listed in
  `output_type_id_order`;

- each sample in joint sample output must be complete, as described in
  the Joint samples section.

Values (such as quantile levels or pmf probabilities) and the
completeness of other output types (such as every quantile level being
present) are not checked.

## Joint samples

In joint sample output, each sample is a draw from a joint distribution
across the values of some task IDs, for one combination of the values of
the other task IDs. `compound_taskid_set` lists the task IDs whose
values are fixed. For example, take task IDs `location` and `horizon`,
and `compound_taskid_set = "location"`. The rows for one location form a
compound modeling task (see [compound modeling
tasks](https://docs.hubverse.io/en/latest/user-guide/sample-output-type.html#compound-modeling-tasks)).
`horizon` is not in the set, so it is a joint across task ID: each
sample is a trajectory, one possible path of the forecast across
horizons for one location. If a model's output for location `"US"` has
rows for horizons 1 to 4, each of that model's samples for `"US"` must
have rows for all four horizons, because downstream tools read each
sample as one draw across them. A sample with rows for horizons 1 and 2
only is incomplete. So are samples drawn separately for each horizon,
each with rows for one horizon only.

The same holds for any `compound_taskid_set`. The rows with the same
`compound_taskid_set` values form a compound modeling task. The task IDs
not in the set are the joint across task IDs, and each sample must have
rows for every combination of their values in its model's rows of its
compound modeling task. Incomplete samples are an error, and the error
message proposes a `compound_taskid_set` under which every sample is
complete, where one exists.

`compound_taskid_set` sets the finest compound modeling task that a
sample may cover, and a sample may also span several. In the example
above, with `compound_taskid_set = "location"`, a sample drawn across
all locations is coarser than the set, and is valid. Downstream tools
typically use the dependence structure that `compound_taskid_set` sets,
so they treat the rows of that sample for each location as a separate
sample, and the dependence across locations is dropped. A message
reports how many samples are coarser.

A sample ID identifies a draw only within one round. Include the round
ID column in `compound_taskid_set` when `model_out_tbl` has rows for
more than one round. Without it, samples that reuse IDs across rounds
are read as one sample drawn across rounds.

Some hubs have derived task IDs, whose values are computed from other
task IDs. For example, `target_end_date` is often `reference_date` plus
`horizon` weeks. A sample with rows for one `reference_date` and one
`horizon` therefore also has rows for only one `target_end_date`. So a
derived task ID belongs in `compound_taskid_set` when every task ID it
is derived from is in it. Take samples that each have rows for one
`reference_date`, `location` and `horizon`, and so for one
`target_end_date`. These samples are effectively marginal, so their set
must include `target_end_date`:
`c("reference_date", "location", "horizon", "target_end_date")`. If the
set inadvertently leaves out `target_end_date`, as
`c("reference_date", "location", "horizon")` does, the result is a joint
object whose `joint_across` is `target_end_date`, despite each sample
having rows for only one `target_end_date`, so there are no values of it
for the sample to be drawn across. Joint scores or other joint analyses
of such an object can be meaningless or misleading. The hub's
documentation, such as its README, describes its derived task IDs and
the task IDs they are derived from.

## Model output in a hub and downstream

In a hub, each entry of `model_tasks` in `tasks.json` has its own output
type settings, and model output is validated against each entry on its
own. Samples in different entries are independent.

Downstream tools, such as those that plot, ensemble or score model
output, work on model output that may combine rows from several rounds
and `model_tasks` entries, each with its own settings. These tools
assume the rows are comparable: one `compound_taskid_set` for all sample
output and one `output_type_id_order` for all ordinal pmf output. Many
also need these settings to work with the data. Scoring, for example,
needs the task IDs that samples are joint across and the order of the
categories for pmf predictions of ordinal variables. The constructors
take these values as arguments and store them as attributes of the
object, so downstream tools can read them. The constructors check that
all the rows of the object are consistent with these settings, for
sample output as described in the Joint samples section.

For ordinal pmf output, each category must mean the same thing in every
row. A forecast may leave out optional categories. But rounds or
`model_tasks` entries whose categories are defined differently, for
example where a round adds a category between existing ones or splits
one, are not comparable. Combined under one merged order, their scores
change. Convert and score such output separately.

For example, a hub config has two `model_tasks` entries, one for target
`"wk inc flu hosp"` and one for target `"wk inc flu death"`. Each entry
has `compound_taskid_set` `["reference_date", "location"]`, so each
sample is a trajectory across horizons for one location and one target.
When model output for both targets is collected together, converting it
with the `model_tasks` entries' `compound_taskid_set`,
`c("reference_date", "location")`, errors. With that set, each sample is
expected to be joint across both targets, and no sample has rows for
both. With `"target"` added to the set,
`c("reference_date", "location", "target")`, the conversion succeeds,
because then each sample is only required to be joint across horizons.

Construct the object from the data you plan to pass to downstream tools,
after any filtering or other changes. The constructors check the object
when it is created. A modified object keeps its class and attributes,
for example after
[`dplyr::filter()`](https://dplyr.tidyverse.org/reference/filter.html)
or
[`dplyr::select()`](https://dplyr.tidyverse.org/reference/select.html),
but its data is not checked against them again. To check a modified
object, call the constructor on it again with the same
`output_type_id_order` or `compound_taskid_set`. Without them, the
constructor returns a nominal pmf or marginal samples.

## See also

[`as_model_out_tbl()`](https://hubverse-org.github.io/hubUtils/dev/reference/as_model_out_tbl.md)
to create a `model_out_tbl`, and
[`get_joint_across()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_joint_across.md)
for the task IDs that joint samples are drawn across.

## Examples

``` r
# Model output from one round of an example forecast hub.
forecasts <- hubExamples::forecast_outputs
forecasts <- forecasts[forecasts$reference_date == as.Date("2022-12-17"), ]
model_out_tbl <- as_model_out_tbl(forecasts)
model_out_tbl
#> # A model_out_tbl: 5,112 × 9
#> # Output types:    [6] quantile, median, mean, …
#> # Models:          [3] Flusight-baseline, MOBS-GLEAM_FLUH, PSI-DICE
#> # Task IDs:        reference_date, target, horizon, location, target_end_date
#>    model_id   reference_date target horizon location target_end_date output_type
#>  * <chr>      <date>         <chr>    <int> <chr>    <date>          <chr>      
#>  1 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      quantile   
#>  2 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      quantile   
#>  3 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      quantile   
#>  4 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      quantile   
#>  5 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      quantile   
#>  6 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      quantile   
#>  7 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      quantile   
#>  8 Flusight-… 2022-12-17     wk in…       1 25       2022-12-24      quantile   
#>  9 Flusight-… 2022-12-17     wk in…       1 25       2022-12-24      quantile   
#> 10 Flusight-… 2022-12-17     wk in…       1 25       2022-12-24      quantile   
#> # ℹ 5,102 more rows
#> # ℹ 2 more variables: output_type_id <chr>, value <dbl>

# Rows of other output types are dropped with a warning, and
# `output_type_id` is converted to numeric.
as_model_out_quantile(model_out_tbl)
#> Warning: Dropped 4944 rows of output types "median", "mean", "sample", "pmf", and "cdf".
#> # A quantile model_out_tbl: 168 × 9
#> # Models:                   [3] Flusight-baseline, MOBS-GLEAM_FLUH, PSI-DICE
#> # Task IDs:                 reference_date, target, horizon, location,
#> #   target_end_date
#>    model_id   reference_date target horizon location target_end_date output_type
#>  * <chr>      <date>         <chr>    <int> <chr>    <date>          <chr>      
#>  1 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      quantile   
#>  2 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      quantile   
#>  3 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      quantile   
#>  4 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      quantile   
#>  5 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      quantile   
#>  6 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      quantile   
#>  7 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      quantile   
#>  8 Flusight-… 2022-12-17     wk in…       1 25       2022-12-24      quantile   
#>  9 Flusight-… 2022-12-17     wk in…       1 25       2022-12-24      quantile   
#> 10 Flusight-… 2022-12-17     wk in…       1 25       2022-12-24      quantile   
#> # ℹ 158 more rows
#> # ℹ 2 more variables: output_type_id <dbl>, value <dbl>

pmf <- model_out_tbl[model_out_tbl$output_type == "pmf", ]
# Without an order, a pmf is nominal.
as_model_out_pmf(pmf)
#> # A nominal pmf model_out_tbl: 96 × 9
#> # Models:                      [3] Flusight-baseline, MOBS-GLEAM_FLUH, PSI-DICE
#> # Task IDs:                    reference_date, target, horizon, location,
#> #   target_end_date
#>    model_id   reference_date target horizon location target_end_date output_type
#>  * <chr>      <date>         <chr>    <int> <chr>    <date>          <chr>      
#>  1 Flusight-… 2022-12-17     wk fl…       0 25       2022-12-17      pmf        
#>  2 Flusight-… 2022-12-17     wk fl…       0 25       2022-12-17      pmf        
#>  3 Flusight-… 2022-12-17     wk fl…       0 25       2022-12-17      pmf        
#>  4 Flusight-… 2022-12-17     wk fl…       0 25       2022-12-17      pmf        
#>  5 Flusight-… 2022-12-17     wk fl…       1 25       2022-12-24      pmf        
#>  6 Flusight-… 2022-12-17     wk fl…       1 25       2022-12-24      pmf        
#>  7 Flusight-… 2022-12-17     wk fl…       1 25       2022-12-24      pmf        
#>  8 Flusight-… 2022-12-17     wk fl…       1 25       2022-12-24      pmf        
#>  9 Flusight-… 2022-12-17     wk fl…       2 25       2022-12-31      pmf        
#> 10 Flusight-… 2022-12-17     wk fl…       2 25       2022-12-31      pmf        
#> # ℹ 86 more rows
#> # ℹ 2 more variables: output_type_id <fct>, value <dbl>
# With an order, a pmf is ordinal, and `output_type_id` is an ordered
# factor.
as_model_out_pmf(
  pmf,
  output_type_id_order = c("low", "moderate", "high", "very high")
)
#> # An ordinal pmf model_out_tbl: 96 × 9
#> # Models:                       [3] Flusight-baseline, MOBS-GLEAM_FLUH,
#> #   PSI-DICE
#> # Task IDs:                     reference_date, target, horizon, location,
#> #   target_end_date
#> # output_type_id_order:         [4] low, moderate, …, very high
#>    model_id   reference_date target horizon location target_end_date output_type
#>  * <chr>      <date>         <chr>    <int> <chr>    <date>          <chr>      
#>  1 Flusight-… 2022-12-17     wk fl…       0 25       2022-12-17      pmf        
#>  2 Flusight-… 2022-12-17     wk fl…       0 25       2022-12-17      pmf        
#>  3 Flusight-… 2022-12-17     wk fl…       0 25       2022-12-17      pmf        
#>  4 Flusight-… 2022-12-17     wk fl…       0 25       2022-12-17      pmf        
#>  5 Flusight-… 2022-12-17     wk fl…       1 25       2022-12-24      pmf        
#>  6 Flusight-… 2022-12-17     wk fl…       1 25       2022-12-24      pmf        
#>  7 Flusight-… 2022-12-17     wk fl…       1 25       2022-12-24      pmf        
#>  8 Flusight-… 2022-12-17     wk fl…       1 25       2022-12-24      pmf        
#>  9 Flusight-… 2022-12-17     wk fl…       2 25       2022-12-31      pmf        
#> 10 Flusight-… 2022-12-17     wk fl…       2 25       2022-12-31      pmf        
#> # ℹ 86 more rows
#> # ℹ 2 more variables: output_type_id <ord>, value <dbl>

sample <- model_out_tbl[model_out_tbl$output_type == "sample", ]
# Without a compound_taskid_set, samples are marginal.
as_model_out_sample(sample)
#> # A marginal sample model_out_tbl: 2,400 × 9
#> # Models:                          [3] Flusight-baseline, MOBS-GLEAM_FLUH,
#> #   PSI-DICE
#> # Task IDs:                        reference_date, target, horizon, location,
#> #   target_end_date
#> # Compound modeling tasks:         8
#>    model_id   reference_date target horizon location target_end_date output_type
#>  * <chr>      <date>         <chr>    <int> <chr>    <date>          <chr>      
#>  1 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      sample     
#>  2 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      sample     
#>  3 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      sample     
#>  4 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      sample     
#>  5 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      sample     
#>  6 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      sample     
#>  7 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      sample     
#>  8 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      sample     
#>  9 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      sample     
#> 10 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      sample     
#> # ℹ 2,390 more rows
#> # ℹ 2 more variables: output_type_id <chr>, value <dbl>
# With the hub's compound_taskid_set, samples are joint. Here each sample is
# a trajectory across horizons for one location.
as_model_out_sample(
  sample,
  compound_taskid_set = c("reference_date", "location")
)
#> # A joint sample model_out_tbl: 2,400 × 9
#> # Models:                       [3] Flusight-baseline, MOBS-GLEAM_FLUH,
#> #   PSI-DICE
#> # Task IDs:                     reference_date, target, horizon, location,
#> #   target_end_date
#> # compound_taskid_set:          reference_date, location
#> # joint_across:                 target, horizon, target_end_date
#> # Compound modeling tasks:      2
#>    model_id   reference_date target horizon location target_end_date output_type
#>  * <chr>      <date>         <chr>    <int> <chr>    <date>          <chr>      
#>  1 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      sample     
#>  2 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      sample     
#>  3 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      sample     
#>  4 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      sample     
#>  5 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      sample     
#>  6 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      sample     
#>  7 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      sample     
#>  8 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      sample     
#>  9 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      sample     
#> 10 Flusight-… 2022-12-17     wk in…       0 25       2022-12-17      sample     
#> # ℹ 2,390 more rows
#> # ℹ 2 more variables: output_type_id <chr>, value <dbl>
```
