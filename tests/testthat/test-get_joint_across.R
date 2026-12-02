test_that("get_joint_across() returns the task IDs outside the set", {
  task_ids <- c("location", "horizon")
  expect_equal(get_joint_across("location", task_ids), "horizon")
  expect_equal(get_joint_across(character(0), task_ids), task_ids)
  expect_equal(
    get_joint_across(c("horizon", "location"), task_ids),
    character(0)
  )
})

test_that("get_joint_across() errors on invalid input", {
  expect_snapshot(
    get_joint_across("age_group", c("location", "horizon")),
    error = TRUE
  )
  expect_snapshot(get_joint_across("location", 1:2), error = TRUE)
})
