# Subset rows using their positions

[`slice()`](https://dplyr.tidyverse.org/reference/slice.html) lets you
index rows by their (integer) locations. It allows you to select,
remove, and duplicate rows.

## Usage

``` r
# S3 method for class 'dpolars_df'
slice(.data, ..., .by = NULL, .preserve = FALSE)

# S3 method for class 'dpolars_lf'
slice(.data, ..., .by = NULL, .preserve = FALSE)
```

## Arguments

- .data:

  A Polars Data/LazyFrame.

- ...:

  Integer row indices (1-based). Positive values select rows; negative
  values drop rows. Mixing positive and negative values is an error.

- .by:

  Optionally, a selection of columns to group by for just this
  operation.

- .preserve:

  Not supported by `dpolars`.
