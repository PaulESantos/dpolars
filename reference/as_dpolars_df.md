# Convert or test `dpolars` frames

`as_dpolars_df()` and `as_dpolars_lf()` wrap a Polars `DataFrame` /
`LazyFrame` (or an R `data.frame` / `tibble`) in the dedicated
`dpolars_df` / `dpolars_lf` classes so that `dpolars` never conflicts
with `dplyr`, `polars`, or `tidypolars` S3 methods.

## Usage

``` r
as_dpolars_df(x, ...)

as_dpolars_lf(x, ...)

is_dpolars_df(x)

is_dpolars_lf(x)
```

## Arguments

- x:

  A `data.frame`, `tibble`, `polars_data_frame`, or `polars_lazy_frame`.

- ...:

  Passed to `as_dpolars_df()` or `as_dpolars_lf()`.

## Value

A `dpolars_df` or `dpolars_lf` object (for `as_*`), or a logical scalar
(for `is_*`).
