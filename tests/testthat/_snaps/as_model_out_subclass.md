# coarser samples are reported when the sample is marginal

    Code
      x <- as_model_out_sample(sample_tbl(), compound_taskid_set = c("horizon",
        "location"))
    Message
      i 6 samples were identified as coarser than `compound_taskid_set`. Downstream tools treat each as separate samples, one for each compound modeling task it spans.
      i See the sample output type docs (<https://docs.hubverse.io/en/latest/user-guide/sample-output-type.html>).

# other output types are dropped with a warning

    Code
      x <- as_model_out_quantile(mixed_tbl())
    Condition
      Warning in `as_model_out_quantile()`:
      Dropped 5 rows of output types "cdf", "mean", "median", "pmf", and "sample".

# an absent output type is an error

    Code
      as_model_out_cdf(pmf_tbl())
    Condition
      Error in `as_model_out_cdf()`:
      x `model_out_tbl` has no "cdf" output.
      i Output types present: "pmf".

# a model_out_tbl with no rows is an error

    Code
      as_model_out_pmf(x)
    Condition
      Error in `as_model_out_pmf()`:
      ! `model_out_tbl` has no rows, so no "pmf" output.

# input that is not a model_out_tbl is an error

    Code
      as_model_out_pmf(tibble::as_tibble(pmf_tbl()))
    Condition
      Error in `as_model_out_pmf()`:
      x `model_out_tbl` must be a <model_out_tbl>, not a tibble.
      i Use `as_model_out_tbl()` to convert it.

# non-numeric quantile output_type_id is an error

    Code
      as_model_out_quantile(x)
    Condition
      Error in `as_model_out_quantile()`:
      x The `output_type_id` of quantile output must be numeric.
      ! Value that cannot be converted: "q50".

# non-character pmf output_type_id is an error

    Code
      as_model_out_pmf(x)
    Condition
      Error in `as_model_out_pmf()`:
      ! `output_type_id` must be a character or factor column, not an integer vector.

# pmf categories missing from output_type_id_order are an error

    Code
      as_model_out_pmf(pmf_tbl(), output_type_id_order = c("low", "high"))
    Condition
      Error in `as_model_out_pmf()`:
      x `model_out_tbl` has pmf category not listed in `output_type_id_order`: "moderate".

# invalid set arguments are errors

    Code
      as_model_out_pmf(pmf_tbl(), output_type_id_order = 1:3)
    Condition
      Error in `as_model_out_pmf()`:
      ! `output_type_id_order` must be a character vector, not an integer vector.

---

    Code
      as_model_out_pmf(pmf_tbl(), output_type_id_order = c("low", NA))
    Condition
      Error in `as_model_out_pmf()`:
      ! `output_type_id_order` must not contain missing values.

---

    Code
      as_model_out_sample(sample_tbl(), compound_taskid_set = c("location",
        "location"))
    Condition
      Error in `as_model_out_sample()`:
      ! `compound_taskid_set` must not contain duplicates: "location".

# compound_taskid_set columns that are not task IDs are an error

    Code
      as_model_out_sample(sample_tbl(), compound_taskid_set = "age_group")
    Condition
      Error in `as_model_out_sample()`:
      x `compound_taskid_set` names a column that is not a task ID column of `model_out_tbl`: "age_group".
      i Use only task ID columns of `model_out_tbl`: "location" and "horizon".

# samples finer than compound_taskid_set are incomplete

    Code
      as_model_out_sample(sample_tbl(), compound_taskid_set = character(0))
    Condition
      Error in `as_model_out_sample()`:
      x Samples are expected to be joint across task IDs "location" and "horizon", but 4 incomplete samples do not have rows for every "location" value in the data for the same model_id and `compound_taskid_set` values, as required.
      i With `compound_taskid_set = "location"`, every sample is complete.
      i If `model_out_tbl` combines model_tasks entries or rounds whose samples are drawn differently, consider converting each separately.
      i See the sample output type docs (<https://docs.hubverse.io/en/latest/user-guide/sample-output-type.html>).

# a sample fixed on one of several joint task IDs is incomplete

    Code
      as_model_out_sample(tbl, compound_taskid_set = "location")
    Condition
      Error in `as_model_out_sample()`:
      x Samples are expected to be joint across task IDs "horizon" and "age_group", but 8 incomplete samples do not have rows for every "age_group" value in the data for the same model_id and `compound_taskid_set` values, as required.
      i With `compound_taskid_set = c("location", "age_group")`, every sample is complete.
      i If `model_out_tbl` combines model_tasks entries or rounds whose samples are drawn differently, consider converting each separately.
      i See the sample output type docs (<https://docs.hubverse.io/en/latest/user-guide/sample-output-type.html>).

# samples coarser than compound_taskid_set are valid

    Code
      x <- as_model_out_sample(tbl, compound_taskid_set = "location")
    Message
      i 2 samples were identified as coarser than `compound_taskid_set`. Downstream tools treat each as separate samples, one for each compound modeling task it spans.
      i See the sample output type docs (<https://docs.hubverse.io/en/latest/user-guide/sample-output-type.html>).

# a misspelled argument is an error

    Code
      as_model_out_pmf(pmf_tbl(), output_type_id_ordr = "low")
    Condition
      Error in `as_model_out_pmf()`:
      ! `...` must be empty.
      x Problematic argument:
      * output_type_id_ordr = "low"

# samples incomplete on different task IDs are reported together

    Code
      as_model_out_sample(tbl, compound_taskid_set = "location")
    Condition
      Error in `as_model_out_sample()`:
      x Samples are expected to be joint across task IDs "horizon" and "target", but 2 incomplete samples do not have rows for every "horizon" or "target" value in the data for the same model_id and `compound_taskid_set` values, as required.
      i If the samples are not meant to be joint, omit `compound_taskid_set` to get marginal sample output.
      i If `model_out_tbl` combines model_tasks entries or rounds whose samples are drawn differently, consider converting each separately.
      i See the sample output type docs (<https://docs.hubverse.io/en/latest/user-guide/sample-output-type.html>).

# samples of modeling tasks with one target each are incomplete

    Code
      as_model_out_sample(tbl, compound_taskid_set = "location")
    Condition
      Error in `as_model_out_sample()`:
      x Samples are expected to be joint across task IDs "target" and "horizon", but 4 incomplete samples do not have rows for every "target" value in the data for the same model_id and `compound_taskid_set` values, as required.
      i With `compound_taskid_set = c("location", "target")`, every sample is complete.
      i If `model_out_tbl` combines model_tasks entries or rounds whose samples are drawn differently, consider converting each separately.
      i See the sample output type docs (<https://docs.hubverse.io/en/latest/user-guide/sample-output-type.html>).

# samples of modeling tasks with several targets each are incomplete

    Code
      as_model_out_sample(tbl, compound_taskid_set = "location")
    Condition
      Error in `as_model_out_sample()`:
      x Samples are expected to be joint across task IDs "target" and "horizon", but 4 incomplete samples do not have rows for every "target" value in the data for the same model_id and `compound_taskid_set` values, as required.
      i With `compound_taskid_set = c("location", "target")`, every sample is complete.
      i If `model_out_tbl` combines model_tasks entries or rounds whose samples are drawn differently, consider converting each separately.
      i See the sample output type docs (<https://docs.hubverse.io/en/latest/user-guide/sample-output-type.html>).

# a sample missing some horizons is incomplete

    Code
      as_model_out_sample(tbl, compound_taskid_set = "location")
    Condition
      Error in `as_model_out_sample()`:
      x Samples are expected to be joint across task ID "horizon", but 1 incomplete sample does not have rows for every "horizon" value in the data for the same model_id and `compound_taskid_set` values, as required.
      i If the samples are not meant to be joint, omit `compound_taskid_set` to get marginal sample output.
      i If `model_out_tbl` combines model_tasks entries or rounds whose samples are drawn differently, consider converting each separately.
      i See the sample output type docs (<https://docs.hubverse.io/en/latest/user-guide/sample-output-type.html>).

# no set is proposed when samples miss combinations of values

    Code
      as_model_out_sample(tbl, compound_taskid_set = "location")
    Condition
      Error in `as_model_out_sample()`:
      x Samples are expected to be joint across task IDs "horizon" and "age_group", but 2 incomplete samples do not have rows for every combination of their values in the data for the same model_id and `compound_taskid_set` values, as required.
      i If `model_out_tbl` combines model_tasks entries or rounds whose samples are drawn differently, consider converting each separately.
      i Incomplete samples of "team1-model": "s1" and "s2".
      i See the sample output type docs (<https://docs.hubverse.io/en/latest/user-guide/sample-output-type.html>).

# incomplete samples of at most five models are listed

    Code
      as_model_out_sample(tbl, compound_taskid_set = "location")
    Condition
      Error in `as_model_out_sample()`:
      x Samples are expected to be joint across task IDs "horizon" and "age_group", but 12 incomplete samples do not have rows for every combination of their values in the data for the same model_id and `compound_taskid_set` values, as required.
      i If `model_out_tbl` combines model_tasks entries or rounds whose samples are drawn differently, consider converting each separately.
      i Incomplete samples of "team1-model": "s1" and "s2".
      i Incomplete samples of "team2-model": "s1" and "s2".
      i Incomplete samples of "team3-model": "s1" and "s2".
      i Incomplete samples of "team4-model": "s1" and "s2".
      i Incomplete samples of "team5-model": "s1" and "s2".
      i Incomplete samples of 1 more model are not shown.
      i See the sample output type docs (<https://docs.hubverse.io/en/latest/user-guide/sample-output-type.html>).

