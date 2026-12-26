# Select rows with the lowest or highest values of a variable

Select rows with the lowest or highest values of a variable

## Usage

``` r
# S3 method for class 'dpolars_df'
slice_min(
  .data,
  order_by,
  ...,
  n,
  prop,
  by = NULL,
  with_ties = TRUE,
  na_rm = TRUE
)

# S3 method for class 'dpolars_lf'
slice_min(
  .data,
  order_by,
  ...,
  n,
  prop,
  by = NULL,
  with_ties = TRUE,
  na_rm = TRUE
)

# S3 method for class 'dpolars_df'
slice_max(
  .data,
  order_by,
  ...,
  n,
  prop,
  by = NULL,
  with_ties = TRUE,
  na_rm = TRUE
)

# S3 method for class 'dpolars_lf'
slice_max(
  .data,
  order_by,
  ...,
  n,
  prop,
  by = NULL,
  with_ties = TRUE,
  na_rm = TRUE
)
```

## Arguments

- .data:

  A Polars Data/LazyFrame.

- order_by:

  Variable or function of variables to order by.

- ...:

  Unused, must be empty.

- n, prop:

  Provide either `n`, the number of rows, or `prop`, the proportion of
  rows to select. If neither are supplied, `n = 1` will be used.

- by:

  Optionally, a selection of columns to group by for just this
  operation.

- with_ties:

  Should ties be kept together? Defaults to `TRUE`.

- na_rm:

  Should missing values in `order_by` be removed? Defaults to `TRUE`.
