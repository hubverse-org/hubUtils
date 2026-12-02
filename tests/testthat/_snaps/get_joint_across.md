# get_joint_across() errors on invalid input

    Code
      get_joint_across("age_group", c("location", "horizon"))
    Condition
      Error in `get_joint_across()`:
      ! `compound_taskid_set` names a task ID not in `task_ids`: "age_group".

---

    Code
      get_joint_across("location", 1:2)
    Condition
      Error in `get_joint_across()`:
      ! `task_ids` must be a character vector, not an integer vector.

