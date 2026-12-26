# Transform each group to an arbitrary number of rows

[`reframe()`](https://dplyr.tidyverse.org/reference/reframe.html)
creates a new Data/LazyFrame by applying functions to columns of an
existing Data/LazyFrame. Unlike
[`summarize()`](https://dplyr.tidyverse.org/reference/summarise.html),
[`reframe()`](https://dplyr.tidyverse.org/reference/reframe.html) allows
each group to return any number of rows and always returns an ungrouped
result.

## Usage

``` r
# S3 method for class 'dpolars_df'
reframe(.data, ..., .by = NULL)

# S3 method for class 'dpolars_lf'
reframe(.data, ..., .by = NULL)
```

## Arguments

- .data:

  A Polars Data/LazyFrame.

- ...:

  \<[`data-masking`](https://rlang.r-lib.org/reference/args_data_masking.html)\>
  Name-value pairs of summary functions.

- .by:

  Optionally, a selection of columns to group by for just this
  operation.
