# column renaming works

    Code
      as_model_out_tbl(x, output_type_col = output_type_col)
    Condition
      Error in `as_model_out_tbl()`:
      x `output_type_col` value "output_type_rename_error" not a valid column name in `x`
      ! Must be one of "forecast_date", "horizon", "target", "location", "output_type_rename", "output_type_id", "value", and "model_id"

# validating model_out_tbl std column datatypes works

    Code
      as_model_out_tbl(tbl)
    Condition
      Error in `validate_model_out_tbl()`:
      x Wrong datatypes detected in standard columns:
      ! Column `output_type` should be one of <character/factor>, not <integer>.
      ! Column `value` should be <numeric>, not <character>.

