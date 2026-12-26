# Using dplyr and dpolars Together Without Conflicts

A common question when adopting an alternative `dplyr` backend is
whether loading both packages creates name conflicts (like
[`stats::filter()`](https://rdrr.io/r/stats/filter.html) or
[`MASS::select()`](https://rdrr.io/pkg/MASS/man/lm.ridge.html)). With
**`dpolars`, there are no conflicts with `dplyr`, `polars`, or
`tidypolars`**.

## Why There Are No Conflicts

`dpolars` does **not** export new versions of
[`filter()`](https://dplyr.tidyverse.org/reference/filter.html),
[`select()`](https://dplyr.tidyverse.org/reference/select.html),
[`mutate()`](https://dplyr.tidyverse.org/reference/mutate.html),
[`summarize()`](https://dplyr.tidyverse.org/reference/summarise.html),
[`rows_insert()`](https://dplyr.tidyverse.org/reference/rows.html), etc.
Instead, it registers **S3 methods** on its own dedicated classes
(`dpolars_df` and `dpolars_lf`):

- Plain `data.frame` / `tibble` objects dispatch to **`dplyr`**.
- `dpolars_df` / `dpolars_lf` objects (created with
  [`as_dpolars_df()`](https://paulesantos.github.io/dpolars/reference/as_dpolars_df.md)
  /
  [`as_dpolars_lf()`](https://paulesantos.github.io/dpolars/reference/as_dpolars_df.md))
  dispatch to **`dpolars`**.
- `polars_data_frame` / `polars_lazy_frame` objects remain untouched for
  **`polars`** and **`tidypolars`**.

You can load all packages in **any order**:

``` r

library(dplyr)
library(tidypolars)
library(dpolars) # 0 S3 overwrites, 0 masked objects
```

## Using `dplyr` and `dpolars` in the Same Workflow

``` r

library(dplyr)
library(dpolars)

# Start with a regular tibble (dplyr)
sales_tbl <- tibble::tibble(
  id = 1:5,
  region = c("north", "north", "south", "south", "north"),
  amount = c(100, 250, 80, NA, 150)
)

# 1. Lazy pipeline in Polars (dpolars, identical dplyr syntax)
summary_pl <- as_dpolars_lf(sales_tbl) |>
  filter(!is.na(amount)) |>
  mutate(amount_tax = amount * 1.18) |>
  group_by(region) |>
  summarize(
    n = n(),
    total = sum(amount_tax),
    avg = mean(amount_tax)
  ) |>
  arrange(desc(total)) |>
  collect() |>
  as_tibble()

# 2. Update and insert rows with rows_upsert() in dpolars (DataFrame)
updates_pl <- as_dpolars_df(tibble::tibble(
  id = c(4L, 6L),
  region = c("south", "central"),
  amount = c(120, 300)
))

sales_updated <- as_dpolars_df(sales_tbl) |>
  rows_upsert(updates_pl, by = "id") |>
  as_tibble()

# 3. Continue with standard dplyr on the resulting tibble
final_report <- sales_updated |>
  left_join(summary_pl, by = "region") |>
  mutate(share_pct = round(100 * amount / total, 1)) |>
  select(id, region, amount, total, share_pct)
```

Every verb (`filter`, `mutate`, `group_by`, `summarize`, `arrange`,
`rows_upsert`, `left_join`, `select`) uses the exact same name on
`tibble`, `dpolars_df`, and `dpolars_lf`, **without prefixes or
collisions**.

## Checking S3 Dispatch

You can inspect which method is registered for each class:

``` r

methods("filter")
methods("rows_upsert")
```

## Only Exception: Non-Generic `dplyr` Functions

A few `dplyr` functions are **not S3 generics** and therefore cannot
dispatch by class. `dpolars` exposes them with an explicit `_dpolars`
suffix:

| `dplyr` (non-generic) | `dpolars` |
|:---|:---|
| [`dplyr::bind_rows()`](https://dplyr.tidyverse.org/reference/bind_rows.html) | [`bind_rows_dpolars()`](https://paulesantos.github.io/dpolars/reference/bind_rows_dpolars.md) |
| [`dplyr::bind_cols()`](https://dplyr.tidyverse.org/reference/bind_cols.html) | [`bind_cols_dpolars()`](https://paulesantos.github.io/dpolars/reference/bind_cols_dpolars.md) |

To invoke a vector translation without attaching its source package, use
`.dp$` (for example, `.dp$between_dplyr(x, 1, 3)`).
