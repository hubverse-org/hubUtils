# Package index

## Hub configuration

Read hub configuration and model metadata files, and get hub-level
settings from them.

- [`read_config()`](https://hubverse-org.github.io/hubUtils/dev/reference/read_config.md)
  : Read a hub config file into R
- [`read_config_file()`](https://hubverse-org.github.io/hubUtils/dev/reference/read_config_file.md)
  : Read a JSON config file from a path
- [`as_config()`](https://hubverse-org.github.io/hubUtils/dev/reference/as_config.md)
  : Coerce a config list to a config class object
- [`read_model_metadata()`](https://hubverse-org.github.io/hubUtils/dev/reference/read_model_metadata.md)
  : Read a model metadata file into R
- [`get_hub_timezone()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_hub_timezone.md)
  [`get_hub_model_output_dir()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_hub_timezone.md)
  [`get_hub_file_formats()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_hub_timezone.md)
  [`get_hub_derived_task_ids()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_hub_timezone.md)
  : Get hub configuration fields

## Rounds and model tasks

Get the rounds, model tasks, task IDs and output types a hub’s
`tasks.json` config sets, and the values they allow.

- [`get_round_config()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_round_config.md)
  : Get the configuration of a given round
- [`get_round_idx()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_round_idx.md)
  [`get_round_ids()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_round_idx.md)
  : Utilities for accessing round ID metadata
- [`get_round_model_tasks()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_round_model_tasks.md)
  : Get the model tasks for a given round
- [`get_round_output_type_names()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_round_output_type_names.md)
  : Get output type names for a given round
- [`get_round_task_id_names()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_round_task_id_names.md)
  : Get task ID names for a given round
- [`get_round_value_sets_config()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_round_value_sets_config.md)
  : Get the values each modeling task in a round allows
- [`get_task_id_names()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_task_id_names.md)
  : Get hub task IDs
- [`get_task_id_type()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_task_id_type.md)
  : Get the data type of a task ID
- [`get_task_id_values()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_task_id_values.md)
  : Get the values a task ID takes
- [`get_config_tid()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_config_tid.md)
  : Get the name of the output type id column based on the schema
  version
- [`get_derived_task_ids_config()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_derived_task_ids_config.md)
  [`get_config_derived_task_ids()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_derived_task_ids_config.md)
  : Get hub or round level derived task IDs

## Target data configuration

Get the properties a hub’s `target-data.json` config sets.

- [`get_date_col()`](https://hubverse-org.github.io/hubUtils/dev/reference/target-data-utils.md)
  [`get_observable_unit()`](https://hubverse-org.github.io/hubUtils/dev/reference/target-data-utils.md)
  [`get_versioned()`](https://hubverse-org.github.io/hubUtils/dev/reference/target-data-utils.md)
  [`get_has_output_type_ids()`](https://hubverse-org.github.io/hubUtils/dev/reference/target-data-utils.md)
  [`get_non_task_id_schema()`](https://hubverse-org.github.io/hubUtils/dev/reference/target-data-utils.md)
  [`has_target_data_config()`](https://hubverse-org.github.io/hubUtils/dev/reference/target-data-utils.md)
  : Get target data configuration properties

## Schemas and schema versions

Get the hubverse JSON schemas, and find and compare the schema version a
hub’s config uses.

- [`get_schema()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_schema.md)
  : Download a schema

- [`get_schema_url()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_schema_url.md)
  : Get the JSON schema download URL for a given config file version

- [`get_schema_valid_versions()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_schema_valid_versions.md)
  : Get a vector of valid schema version

- [`get_schema_version_latest()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_schema_version_latest.md)
  : Get the latest schema version

- [`get_version_config()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_version_config.md)
  [`get_version_file()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_version_config.md)
  [`get_version_hub()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_version_config.md)
  : Get hub config schema versions

- [`extract_schema_version()`](https://hubverse-org.github.io/hubUtils/dev/reference/extract_schema_version.md)
  :

  Extract the schema version from a schema `id` or config
  `schema_version` property character string

- [`version_equal()`](https://hubverse-org.github.io/hubUtils/dev/reference/version_equal.md)
  [`version_gte()`](https://hubverse-org.github.io/hubUtils/dev/reference/version_equal.md)
  [`version_gt()`](https://hubverse-org.github.io/hubUtils/dev/reference/version_equal.md)
  [`version_lte()`](https://hubverse-org.github.io/hubUtils/dev/reference/version_equal.md)
  [`version_lt()`](https://hubverse-org.github.io/hubUtils/dev/reference/version_equal.md)
  :

  Compare hub config `schema_version`s to specific version numbers from
  a variety of sources

- [`is_v3_config()`](https://hubverse-org.github.io/hubUtils/dev/reference/is_v3_config.md)
  : Is config list representation using v3.0.0 schema?

- [`is_v3_config_file()`](https://hubverse-org.github.io/hubUtils/dev/reference/is_v3_config_file.md)
  : Is config file using v3.0.0 schema?

- [`is_v3_hub()`](https://hubverse-org.github.io/hubUtils/dev/reference/is_v3_hub.md)
  : Is hub configured using v3.0.0 schema?

- [`check_deprecated_schema()`](https://hubverse-org.github.io/hubUtils/dev/reference/check_deprecated_schema.md)
  : Check whether a config file is using a deprecated schema

## Model output

Convert model output to a `model_out_tbl` or one of its output-type
subclasses, and work with its columns.

- [`as_model_out_tbl()`](https://hubverse-org.github.io/hubUtils/dev/reference/as_model_out_tbl.md)
  :

  Convert model output to a `model_out_tbl` class object.

- [`validate_model_out_tbl()`](https://hubverse-org.github.io/hubUtils/dev/reference/validate_model_out_tbl.md)
  :

  Validate a `model_out_tbl` object.

- [`as_model_out_quantile()`](https://hubverse-org.github.io/hubUtils/dev/reference/as_model_out_subclass.md)
  [`as_model_out_cdf()`](https://hubverse-org.github.io/hubUtils/dev/reference/as_model_out_subclass.md)
  [`as_model_out_mean()`](https://hubverse-org.github.io/hubUtils/dev/reference/as_model_out_subclass.md)
  [`as_model_out_median()`](https://hubverse-org.github.io/hubUtils/dev/reference/as_model_out_subclass.md)
  [`as_model_out_pmf()`](https://hubverse-org.github.io/hubUtils/dev/reference/as_model_out_subclass.md)
  [`as_model_out_sample()`](https://hubverse-org.github.io/hubUtils/dev/reference/as_model_out_subclass.md)
  :

  Convert a `model_out_tbl` to an output-type subclass

- [`get_joint_across()`](https://hubverse-org.github.io/hubUtils/dev/reference/get_joint_across.md)
  : Get the task IDs that samples are joint across

- [`convert_output_type()`](https://hubverse-org.github.io/hubUtils/dev/reference/convert_output_type.md)
  : Transform between output types

- [`model_id_merge()`](https://hubverse-org.github.io/hubUtils/dev/reference/model_id_merge.md)
  [`model_id_split()`](https://hubverse-org.github.io/hubUtils/dev/reference/model_id_merge.md)
  :

  Merge/Split model output tbl `model_id` column

- [`subset_task_id_cols()`](https://hubverse-org.github.io/hubUtils/dev/reference/subset_task_id_cols.md)
  [`subset_std_cols()`](https://hubverse-org.github.io/hubUtils/dev/reference/subset_task_id_cols.md)
  :

  Subset a `model_out_tbl` or submission `tbl`.

- [`subset_task_id_names()`](https://hubverse-org.github.io/hubUtils/dev/reference/subset_task_id_names.md)
  : Subset a vector of column names to only include task IDs

## URLs and cloud storage

Check URLs and build URLs to files in cloud storage.

- [`create_s3_url()`](https://hubverse-org.github.io/hubUtils/dev/reference/create_s3_url.md)
  : Create a URL to a file in an S3 bucket

- [`is_github_repo_url()`](https://hubverse-org.github.io/hubUtils/dev/reference/is_github_repo_url.md)
  : Detect if a URL is a GitHub repository URL

- [`is_github_url()`](https://hubverse-org.github.io/hubUtils/dev/reference/is_github_url.md)
  : Detect a URL on github.com

- [`is_s3_base_fs()`](https://hubverse-org.github.io/hubUtils/dev/reference/is_s3_base_fs.md)
  :

  Detect whether An object of class `<SubTreeFileSystem>` represents the
  base path of an S3 file system (i.e. the root of a cloud hub)

- [`is_url()`](https://hubverse-org.github.io/hubUtils/dev/reference/is_url.md)
  : Determine if a string is a URL

- [`is_valid_url()`](https://hubverse-org.github.io/hubUtils/dev/reference/is_valid_url.md)
  : Determine if a URL is valid and reachable

## Data

- [`hub_con_output`](https://hubverse-org.github.io/hubUtils/dev/reference/hub_con_output.md)
  : Example Hub model output data
- [`std_colnames`](https://hubverse-org.github.io/hubUtils/dev/reference/std_colnames.md)
  : Hubverse model output standard column names
