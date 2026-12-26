# Manipulate individual rows of Polars Data/LazyFrames

These S3 methods implement `dplyr`'s `rows_*()` verbs for Polars
`DataFrame` and `LazyFrame` objects without masking `dplyr` functions:

- [`rows_append()`](https://dplyr.tidyverse.org/reference/rows.html)
  appends all rows from `y` to `x`.

- [`rows_insert()`](https://dplyr.tidyverse.org/reference/rows.html)
  adds new rows from `y` whose keys are not in `x`.

- [`rows_update()`](https://dplyr.tidyverse.org/reference/rows.html)
  modifies existing rows in `x` matching keys in `y`.

- [`rows_patch()`](https://dplyr.tidyverse.org/reference/rows.html)
  fills `NA` values in `x` using matching rows from `y`.

- [`rows_upsert()`](https://dplyr.tidyverse.org/reference/rows.html)
  updates matching rows in `x` and inserts new rows from `y`.

- [`rows_delete()`](https://dplyr.tidyverse.org/reference/rows.html)
  deletes rows from `x` matching keys in `y`.

## Usage

``` r
# S3 method for class 'dpolars_df'
rows_append(x, y, ..., copy = FALSE, in_place = FALSE)

# S3 method for class 'dpolars_lf'
rows_append(x, y, ..., copy = FALSE, in_place = FALSE)

# S3 method for class 'dpolars_df'
rows_insert(
  x,
  y,
  by = NULL,
  ...,
  conflict = c("error", "ignore"),
  copy = FALSE,
  in_place = FALSE
)

# S3 method for class 'dpolars_lf'
rows_insert(
  x,
  y,
  by = NULL,
  ...,
  conflict = c("error", "ignore"),
  copy = FALSE,
  in_place = FALSE
)

# S3 method for class 'dpolars_df'
rows_delete(
  x,
  y,
  by = NULL,
  ...,
  unmatched = c("error", "ignore"),
  copy = FALSE,
  in_place = FALSE
)

# S3 method for class 'dpolars_lf'
rows_delete(
  x,
  y,
  by = NULL,
  ...,
  unmatched = c("error", "ignore"),
  copy = FALSE,
  in_place = FALSE
)

# S3 method for class 'dpolars_df'
rows_update(
  x,
  y,
  by = NULL,
  ...,
  unmatched = c("error", "ignore"),
  copy = FALSE,
  in_place = FALSE
)

# S3 method for class 'dpolars_lf'
rows_update(
  x,
  y,
  by = NULL,
  ...,
  unmatched = c("error", "ignore"),
  copy = FALSE,
  in_place = FALSE
)

# S3 method for class 'dpolars_df'
rows_patch(
  x,
  y,
  by = NULL,
  ...,
  unmatched = c("error", "ignore"),
  copy = FALSE,
  in_place = FALSE
)

# S3 method for class 'dpolars_lf'
rows_patch(
  x,
  y,
  by = NULL,
  ...,
  unmatched = c("error", "ignore"),
  copy = FALSE,
  in_place = FALSE
)

# S3 method for class 'dpolars_df'
rows_upsert(x, y, by = NULL, ..., copy = FALSE, in_place = FALSE)

# S3 method for class 'dpolars_lf'
rows_upsert(x, y, by = NULL, ..., copy = FALSE, in_place = FALSE)
```

## Arguments

- x, y:

  Polars DataFrames or LazyFrames.

- ...:

  Unused, must be empty.

- copy:

  Not supported (both `x` and `y` must already be Polars frames).

- in_place:

  Not supported (`in_place = TRUE` errors).

- by:

  Character vector of key column names. Defaults to the first column of
  `y` (matching `dplyr`).

- conflict:

  For
  [`rows_insert()`](https://dplyr.tidyverse.org/reference/rows.html),
  one of `"error"` (default) or `"ignore"`.

- unmatched:

  For
  [`rows_update()`](https://dplyr.tidyverse.org/reference/rows.html),
  [`rows_patch()`](https://dplyr.tidyverse.org/reference/rows.html), and
  [`rows_delete()`](https://dplyr.tidyverse.org/reference/rows.html),
  one of `"error"` (default) or `"ignore"`.

## Details

For `LazyFrame` inputs, `conflict = "error"` and `unmatched = "error"`
cannot be validated without materializing data; pass `"ignore"` or call
[`collect()`](https://dplyr.tidyverse.org/reference/compute.html) first.
