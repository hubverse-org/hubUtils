# get_round_value_sets_config fails correctly

    Code
      get_round_value_sets_config(config_tasks, round_id = "2022-10-22",
        output_types = c("mean", "median"))
    Condition
      Error in `get_round_value_sets_config()`:
      x "median" is not valid output type.
      i `output_types` must be members of: "pmf", "cdf", "quantile", "sample", and "mean"

---

    Code
      value_sets <- get_round_value_sets_config(config_tasks, round_id = "2022-10-22",
        derived_task_ids = c("target_end_date", "random_task_id"))
    Condition
      Warning in `get_round_value_sets_config()`:
      x "random_task_id" is not valid task ID. Ignored.
      i `derived_task_ids` must be a member of: "reference_date", "target", "horizon", "location", and "target_end_date"

---

    Code
      get_round_value_sets_config(config_tasks, round_id = "2023-05-08",
        derived_task_ids = "location")
    Condition
      Error in `get_round_value_sets_config()`:
      x Derived task IDs cannot have required task ID values.
      ! "location" has required task ID values.

---

    Code
      get_round_value_sets_config(config_tasks_omitted, round_id = "2023-05-08",
        derived_task_ids = "location")
    Condition
      Error in `get_round_value_sets_config()`:
      x Derived task IDs cannot have required task ID values.
      ! "location" has required task ID values.

# get_round_value_sets_config reports conditions against `call`

    Code
      wrapper(output_types = "cdf")
    Condition
      Error in `wrapper()`:
      x "cdf" is not valid output type.
      i `output_types` must be members of: "pmf", "quantile", and "mean"

---

    Code
      wrapper(derived_task_ids = "location")
    Condition
      Error in `wrapper()`:
      x Derived task IDs cannot have required task ID values.
      ! "location" has required task ID values.

---

    Code
      value_sets <- wrapper(derived_task_ids = "random_task_id")
    Condition
      Warning in `wrapper()`:
      x "random_task_id" is not valid task ID. Ignored.
      i `derived_task_ids` must be a member of: "forecast_date", "target", "horizon", "target_date", and "location"

