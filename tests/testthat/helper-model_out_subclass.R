# Fixtures for the tests of the output-type subclasses.

# One row per output type, with a character `output_type_id` as in a
# `model_out_tbl` collected from a hub holding several output types.
mixed_tbl <- function() {
  as_model_out_tbl(data.frame(
    model_id = "team1-model",
    location = "US",
    output_type = c("quantile", "cdf", "mean", "median", "pmf", "sample"),
    output_type_id = c("0.5", "10", NA, NA, "low", "1"),
    value = c(10, 0.4, 11, 10, 0.2, 9)
  ))
}

one_type <- function(output_type) {
  x <- mixed_tbl()
  x[x$output_type == output_type, ]
}

pmf_tbl <- function() {
  as_model_out_tbl(data.frame(
    model_id = "team1-model",
    location = "US",
    output_type = "pmf",
    output_type_id = c("low", "moderate", "high"),
    value = c(0.2, 0.5, 0.3)
  ))
}

# Two models, two locations and two horizons. Each sample of `team1-model`
# is a trajectory across horizons for one location. Each sample of
# `team2-model` spans both locations as well.
sample_tbl <- function() {
  x <- expand.grid(
    location = c("US", "01"),
    horizon = 1:2,
    output_type_id = c("s1", "s2"),
    stringsAsFactors = FALSE
  )
  team1 <- x
  team1$model_id <- "team1-model"
  team1$output_type_id <- paste(team1$location, team1$output_type_id)
  team2 <- x
  team2$model_id <- "team2-model"
  tbl <- rbind(team1, team2)
  tbl$output_type <- "sample"
  tbl$value <- seq_len(nrow(tbl))
  as_model_out_tbl(tbl)
}
