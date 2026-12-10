# a model_out_tbl prints its output types, models and task IDs

    Code
      print(mixed_tbl())
    Output
      # A model_out_tbl: 6 x 5
      # Output types:    [6] quantile, cdf, mean, ...
      # Models:          [1] team1-model
      # Task IDs:        location
        model_id    location output_type output_type_id value
      * <chr>       <chr>    <chr>       <chr>          <dbl>
      1 team1-model US       quantile    0.5             10  
      2 team1-model US       cdf         10               0.4
      3 team1-model US       mean        <NA>            11  
      4 team1-model US       median      <NA>            10  
      5 team1-model US       pmf         low              0.2
      6 team1-model US       sample      1                9  

# each subclass prints its header above the rows

    Code
      print(as_model_out_quantile(one_type("quantile")))
    Output
      # A quantile model_out_tbl: 1 x 5
      # Models:                   [1] team1-model
      # Task IDs:                 location
        model_id    location output_type output_type_id value
      * <chr>       <chr>    <chr>                <dbl> <dbl>
      1 team1-model US       quantile               0.5    10
    Code
      print(as_model_out_cdf(one_type("cdf")))
    Output
      # A cdf model_out_tbl: 1 x 5
      # Models:              [1] team1-model
      # Task IDs:            location
        model_id    location output_type output_type_id value
      * <chr>       <chr>    <chr>       <chr>          <dbl>
      1 team1-model US       cdf         10               0.4
    Code
      print(as_model_out_mean(one_type("mean")))
    Output
      # A mean model_out_tbl: 1 x 5
      # Models:               [1] team1-model
      # Task IDs:             location
        model_id    location output_type output_type_id value
      * <chr>       <chr>    <chr>       <chr>          <dbl>
      1 team1-model US       mean        <NA>              11
    Code
      print(as_model_out_median(one_type("median")))
    Output
      # A median model_out_tbl: 1 x 5
      # Models:                 [1] team1-model
      # Task IDs:               location
        model_id    location output_type output_type_id value
      * <chr>       <chr>    <chr>       <chr>          <dbl>
      1 team1-model US       median      <NA>              10
    Code
      print(as_model_out_pmf(pmf_tbl()))
    Output
      # A nominal pmf model_out_tbl: 3 x 5
      # Models:                      [1] team1-model
      # Task IDs:                    location
        model_id    location output_type output_type_id value
      * <chr>       <chr>    <chr>       <fct>          <dbl>
      1 team1-model US       pmf         low              0.2
      2 team1-model US       pmf         moderate         0.5
      3 team1-model US       pmf         high             0.3
    Code
      print(as_model_out_pmf(pmf_tbl(), output_type_id_order = c("low", "moderate",
        "high")))
    Output
      # An ordinal pmf model_out_tbl: 3 x 5
      # Models:                       [1] team1-model
      # Task IDs:                     location
      # output_type_id_order:         [3] low, moderate, high
        model_id    location output_type output_type_id value
      * <chr>       <chr>    <chr>       <ord>          <dbl>
      1 team1-model US       pmf         low              0.2
      2 team1-model US       pmf         moderate         0.5
      3 team1-model US       pmf         high             0.3
    Code
      print(as_model_out_sample(sample_tbl()), n = 3)
    Output
      # A marginal sample model_out_tbl: 16 x 6
      # Models:                          [2] team1-model, team2-model
      # Task IDs:                        location, horizon
      # Compound modeling tasks:         4
        model_id    location horizon output_type output_type_id value
      * <chr>       <chr>      <int> <chr>       <chr>          <int>
      1 team1-model US             1 sample      US s1              1
      2 team1-model 01             1 sample      01 s1              2
      3 team1-model US             2 sample      US s1              3
      # i 13 more rows
    Code
      print(suppressMessages(as_model_out_sample(sample_tbl(), compound_taskid_set = "location")),
      n = 3)
    Output
      # A joint sample model_out_tbl: 16 x 6
      # Models:                       [2] team1-model, team2-model
      # Task IDs:                     location, horizon
      # compound_taskid_set:          location
      # joint_across:                 horizon
      # Compound modeling tasks:      2
        model_id    location horizon output_type output_type_id value
      * <chr>       <chr>      <int> <chr>       <chr>          <int>
      1 team1-model US             1 sample      US s1              1
      2 team1-model 01             1 sample      01 s1              2
      3 team1-model US             2 sample      US s1              3
      # i 13 more rows

# the models line shows the count, then the first three models

    Code
      print(as_model_out_quantile(x), n = 3)
    Output
      # A quantile model_out_tbl: 12 x 5
      # Models:                   [12] team1-model, team2-model, team3-model, ...
      # Task IDs:                 location
        model_id    location output_type output_type_id value
      * <chr>       <chr>    <chr>                <dbl> <dbl>
      1 team1-model US       quantile               0.5    10
      2 team2-model US       quantile               0.5    10
      3 team3-model US       quantile               0.5    10
      # i 9 more rows

