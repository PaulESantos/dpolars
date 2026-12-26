# dpolars

`dpolars` is a focused R package that provides a **`dplyr` interface
backed by [Polars](https://pola.rs/)** (`DataFrame` and `LazyFrame`).

It builds directly on the `dplyr` core of
[`tidypolars`](https://github.com/etiennebacher/tidypolars)
(v0.20.0.9000, MIT License), removing non-`dplyr` modules (`tidyr`,
`stringr`, `lubridate`, and file I/O helpers) and expanding coverage
across `dplyr` verbs, window/ranking helpers, and set operations.

## Why `dpolars`?

- **Single, focused scope**: only `dplyr` verbs, tidyselect/expression
  translation, and `dplyr` vector helpers on top of Polars.
- **Eager & Lazy**: works seamlessly on both `dpolars_df` and
  `dpolars_lf` (created via
  [`as_dpolars_df()`](https://paulesantos.github.io/dpolars/reference/as_dpolars_df.md)
  /
  [`as_dpolars_lf()`](https://paulesantos.github.io/dpolars/reference/as_dpolars_df.md)).
- **Lightweight dependencies**: requires `polars (>= 2.0.0)` and
  `dplyr (> 1.1.4)` without pulling in `tidyr`, `stringr`, or
  `lubridate`.

## Installation

`polars` is distributed through R-universe:

``` r

Sys.setenv(NOT_CRAN = "true")
install.packages(
  "polars",
  repos = c("https://rpolars.r-universe.dev", "https://cloud.r-project.org")
)
```

For local development of `dpolars`:

``` r

devtools::document()
devtools::load_all()
```

## Quick Example

``` r

library(dplyr)
library(dpolars)

pl_mtcars <- as_dpolars_df(mtcars)

# Daily verbs + new Phase 1 helpers
pl_mtcars |>
  filter(if_any(c(mpg, hp), ~ .x > 150)) |>
  group_by(cyl) |>
  slice_max(order_by = mpg, n = 2) |>
  transmute(cyl, mpg, hp, hp_rank = percent_rank(hp), hp_bucket = ntile(hp, 3))

# Cumulative logic and multi-row summaries with reframe()
pl_mtcars |>
  reframe(
    q = c(0.25, 0.5, 0.75),
    .by = cyl
  )

# Set operations
df1 <- as_dpolars_df(tibble::tibble(x = 1:3, y = c("a", "b", "c")))
df2 <- as_dpolars_df(tibble::tibble(x = 2:4, y = c("b", "c", "d")))

union(df1, df2)
intersect(df1, df2)
setdiff(df1, df2)
symdiff(df1, df2)
setequal(df1, df1)
```

## Coverage of `dplyr` Functions

`dpolars` covers **86 of the 100** non-deprecated, in-memory `dplyr`
data manipulation functions (58 inherited from `tidypolars` + 28 newly
implemented):

| Category | Functions |
|:---|:---|
| **Rows** | `arrange`, `distinct`, `filter`, `filter_out`, `slice`, `slice_head`, `slice_tail`, `slice_sample`, `slice_min`, `slice_max` |
| **Columns** | `mutate`, `transmute`, `select`, `relocate`, `rename`, `rename_with`, `pull` |
| **Groups & Summaries** | `group_by`, `ungroup`, `group_vars`, `group_keys`, `group_split`, `rowwise`, `summarize`/`summarise`, `reframe`, `count`, `add_count`, `tally`, `add_tally` |
| **Joins & Binding** | `inner_join`, `left_join`, `right_join`, `full_join`, `semi_join`, `anti_join`, `cross_join`, `bind_rows_dpolars`, `bind_cols_dpolars` |
| **Row Mutation** | `rows_append`, `rows_insert`, `rows_update`, `rows_patch`, `rows_upsert`, `rows_delete` |
| **Set Operations** | `union`, `union_all`, `intersect`, `setdiff`, `symdiff`, `setequal` *(eager only)* |
| **Selection & Column-wise** | `across`, `if_any`, `if_all`, `pick`, `c_across` *(rowwise)* |
| **Vector & Window Helpers** | `between`, `case_match`, `case_when`, `coalesce`, `consecutive_id`, `cumall`, `cumany`, `cume_dist`, `cummean`, `dense_rank`, `desc`, `first`, `if_else`, `lag`, `last`, `lead`, `min_rank`, `n`, `n_distinct`, `na_if`, `near`, `nth`, `ntile`, `percent_rank`, `recode_values`, `replace_values`, `replace_when`, `row_number`, `when_all`, `when_any` |
| **Lazy & Inspection** | `collect`, `compute`, `explain`, `show_query`, `head`, `tail`, `summary`, `as_tibble` |

## Zero Name Conflicts with `dplyr`, `polars`, and `tidypolars`

`dpolars` registers **S3 methods** on its own `dpolars_df` and
`dpolars_lf` classes (wrapping Polars frames via
[`as_dpolars_df()`](https://paulesantos.github.io/dpolars/reference/as_dpolars_df.md)
/
[`as_dpolars_lf()`](https://paulesantos.github.io/dpolars/reference/as_dpolars_df.md)),
so you can load [`library(dplyr)`](https://dplyr.tidyverse.org),
[`library(polars)`](https://pola-rs.github.io/r-polars/),
[`library(tidypolars)`](https://tidypolars.etiennebacher.com), and
[`library(dpolars)`](https://github.com/PaulESantos/dpolars) in **any
order with zero conflicts**.

- `data.frame` / `tibble` → **`dplyr`**
- `polars_data_frame` / `polars_lazy_frame` → **`tidypolars`** (and
  `polars`)
- `dpolars_df` / `dpolars_lf` → **`dpolars`**

### Out of Scope / Not Yet Implemented (14 functions)

These functions either execute arbitrary R code per group or return
nested R data frames:

- **Group iteration / nesting**: `group_map`, `group_modify`,
  `group_walk`, `group_nest`, `group_trim`, `nest_by`, `nest_join`
- **Context / ordering / display**: `glimpse`, `order_by`, `with_order`,
  `cur_column`, `cur_group`, `cur_group_id`, `cur_group_rows`

## Attribution & License

`dpolars` is released under the **MIT License**. See
[LICENSE.md](https://paulesantos.github.io/dpolars/LICENSE.md) for full
details.

Core translation engine and foundational S3 methods are derived from
[`tidypolars`](https://github.com/etiennebacher/tidypolars) (Copyright
(c) 2023 tidypolars authors: Etienne Bacher, Anatoly Tsyplenkov, Yousa
Mirage).
