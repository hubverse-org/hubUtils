# get_mt_discriminators errors on invalid input

    Code
      get_mt_discriminators(config_tasks, round_id = "2024-01-13")
    Condition
      Error in `get_mt_discriminators()`:
      ! `round_id` must be one of "2024-01-06", not "2024-01-13".
      i Did you mean "2024-01-06"?

---

    Code
      get_mt_discriminators(mtcars, round_id = "2024-01-06")
    Condition
      Error in `get_mt_discriminators()`:
      ! `config_tasks` must be a list, not a data frame.

---

    Code
      get_mt_discriminators(config_tasks, round_id = "2024-01-06", derived_task_ids = 1L)
    Condition
      Error in `get_round_value_sets_config()`:
      ! Assertion on 'derived_task_ids' failed: Must be of type 'character' (or 'NULL'), not 'integer'.

---

    Code
      get_mt_discriminators(config_tasks, round_id = "2024-01-06", derived_task_ids = "foo")[[
        "columns"]]
    Condition
      Warning in `get_mt_discriminators()`:
      x "foo" is not valid task ID. Ignored.
      i `derived_task_ids` must be a member of: "origin_date", "target", "horizon", "location", and "target_end_date"
    Output
      character(0)

