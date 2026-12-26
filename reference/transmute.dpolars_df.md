# Create, modify, and delete columns, keeping only new ones

[`transmute()`](https://dplyr.tidyverse.org/reference/transmute.html)
adds new variables and drops existing ones (keeping grouping variables).
This is a thin wrapper around
[`mutate()`](https://dplyr.tidyverse.org/reference/mutate.html) with
`.keep = "none"`.

## Usage

``` r
# S3 method for class 'dpolars_df'
transmute(.data, ...)

# S3 method for class 'dpolars_lf'
transmute(.data, ...)
```

## Arguments

- .data:

  A Polars Data/LazyFrame

- ...:

  Name-value pairs. The name gives the name of the column in the output.
  The value can be:

  - A vector the same length as the current group (or the whole data
    frame if ungrouped).

  - NULL, to remove the column.

  [`across()`](https://dplyr.tidyverse.org/reference/across.html) is
  mostly supported, except in a few cases. In particular, if the `.cols`
  argument is `where(...)`, it will *not* select variables that were
  created before
  [`across()`](https://dplyr.tidyverse.org/reference/across.html). Other
  select helpers are supported. See the examples.
