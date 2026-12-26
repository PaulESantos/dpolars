# Set operations for Polars Data/LazyFrames

These functions override the set operations to work on Polars DataFrames
and LazyFrames:

- `union_all(x, y)` returns all rows from `x` and `y`, keeping
  duplicates.

- `union(x, y)` returns all unique rows from `x` and `y`.

- `intersect(x, y)` returns unique rows that appear in both `x` and `y`.

- `setdiff(x, y)` returns unique rows in `x` that do not appear in `y`.

- `symdiff(x, y)` returns unique rows that appear in `x` or `y`, but not
  both.

- `setequal(x, y)` checks whether `x` and `y` contain the same rows.

## Usage

``` r
# S3 method for class 'dpolars_df'
union_all(x, y, ...)

# S3 method for class 'dpolars_lf'
union_all(x, y, ...)

# S3 method for class 'dpolars_df'
union(x, y, ...)

# S3 method for class 'dpolars_lf'
union(x, y, ...)

# S3 method for class 'dpolars_df'
intersect(x, y, ...)

# S3 method for class 'dpolars_lf'
intersect(x, y, ...)

# S3 method for class 'dpolars_df'
setdiff(x, y, ...)

# S3 method for class 'dpolars_lf'
setdiff(x, y, ...)

# S3 method for class 'dpolars_df'
symdiff(x, y, ...)

# S3 method for class 'dpolars_lf'
symdiff(x, y, ...)

# S3 method for class 'dpolars_df'
setequal(x, y, ignore_col_order = TRUE, ignore_row_order = TRUE, ...)

# S3 method for class 'dpolars_lf'
setequal(x, y, ignore_col_order = TRUE, ignore_row_order = TRUE, ...)
```

## Arguments

- x, y:

  Polars DataFrames or LazyFrames with compatible columns.

- ...:

  Unused, must be empty.

- ignore_col_order:

  Should the column order be ignored? Defaults to `TRUE`.

- ignore_row_order:

  Should the row order be ignored? Defaults to `TRUE`.
