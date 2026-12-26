# Side-by-Side Examples: dplyr vs dpolars

This vignette shows side-by-side examples of `dplyr` and `dpolars` (in
both *eager* and *lazy* mode) for the functions added in Phases 1, 2,
and 3.

``` r

library(dplyr)
library(dpolars)

df <- tibble::tibble(
  g = c("a", "a", "a", "b", "b"),
  x = c(10, 20, 20, 30, NA),
  y = c(1, 5, 3, 2, 4)
)

pl_df <- as_dpolars_df(df)
pl_lf <- as_dpolars_lf(df)
```

## Phase 1: `transmute`, `add_tally`, `if_any`, `if_all`, `slice*`

### `transmute()` and `add_tally()`

``` r

# dplyr
df |> group_by(g) |> transmute(total = x + y, y)
df |> group_by(g) |> add_tally(name = "n_grp")

# dpolars (eager)
pl_df |> group_by(g) |> transmute(total = x + y, y)
pl_df |> group_by(g) |> add_tally(name = "n_grp")

# dpolars (lazy)
pl_lf |> group_by(g) |> transmute(total = x + y, y) |> collect()
```

### `if_any()` and `if_all()`

``` r

# dplyr
df |> filter(if_any(c(x, y), ~ .x > 15))
df |> filter(if_all(c(x, y), ~ .x > 2))

# dpolars
pl_df |> filter(if_any(c(x, y), ~ .x > 15))
pl_df |> filter(if_all(c(x, y), ~ .x > 2))
```

### `slice()`, `slice_min()`, and `slice_max()`

``` r

# dplyr
df |> slice(1, 3)
df |> slice(-2)
df |> slice_min(x, n = 1, with_ties = TRUE)
df |> slice_max(y, n = 1, with_ties = FALSE, by = g)

# dpolars
pl_df |> slice(1, 3)
pl_df |> slice(-2)
pl_df |> slice_min(x, n = 1, with_ties = TRUE)
pl_df |> slice_max(y, n = 1, with_ties = FALSE, by = g)
```

## Phase 2: Ranking, Cumulative Helpers, `reframe`, `pick`, `c_across`

### Ranking and Cumulative Functions

``` r

# dplyr
df |>
  mutate(
    pr = percent_rank(x),
    cd = cume_dist(x),
    nt = ntile(x, 2),
    cm = cummean(y),
    ca = cumany(y > 3),
    cl = cumall(y < 5)
  )

# dpolars (eager or lazy with collect())
pl_df |>
  mutate(
    pr = percent_rank(x),
    cd = cume_dist(x),
    nt = ntile(x, 2),
    cm = cummean(y),
    ca = cumany(y > 3),
    cl = cumall(y < 5)
  )
```

### `reframe()`, `pick()`, and `c_across()`

``` r

# reframe(): multi-row group outputs (always returns an ungrouped frame)
df |> group_by(g) |> reframe(vals = unique(x))
pl_df |> group_by(g) |> reframe(vals = unique(x))

# pick(): selects columns as a Polars struct
df |> summarize(nd = n_distinct(pick(g, y)))
pl_df |> summarize(nd = n_distinct(pick(g, y)))

# c_across(): row-wise aggregation inside rowwise()
df |> rowwise() |> mutate(s = sum(c_across(x:y))) |> ungroup()
pl_df |> rowwise() |> mutate(s = sum(c_across(x:y))) |> ungroup()
```

## Phase 3: Set Operations

``` r

df1 <- tibble::tibble(x = c(1, 2, 2, NA), y = c("a", "b", "b", "z"))
df2 <- tibble::tibble(y = c("b", "c", "z"), x = c(2, 3, NA))

pl1 <- as_dpolars_df(df1)
pl2 <- as_dpolars_df(df2)

# dplyr vs dpolars
union_all(pl1, pl2)
union(pl1, pl2)
intersect(pl1, pl2)
setdiff(pl1, pl2)
symdiff(pl1, pl2)
setequal(pl1, pl1) # DataFrame only; call collect() on LazyFrames first
```
