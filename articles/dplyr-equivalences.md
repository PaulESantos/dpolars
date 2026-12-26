# Equivalences Between dplyr and dpolars

`dpolars` provides a **`dplyr`** interface backed by **Polars**
(`DataFrame` and `LazyFrame`). This vignette summarizes the mapping
between `dplyr` functions and their `dpolars` implementations, including
*lazy* support and notable differences or unsupported arguments.

> **Coverage summary**: 86 of 100 non-deprecated, in-memory `dplyr` data
> manipulation functions (58 inherited from the `tidypolars` core + 28
> added in `dpolars`).

## Using the Equivalences

``` r

library(dplyr)
library(dpolars)

pl_df <- as_dpolars_df(mtcars) # Eager (DataFrame)
pl_lf <- as_dpolars_lf(mtcars) # Lazy  (LazyFrame)
```

S3 verbs dispatch automatically based on the object class (`dpolars_df`
or `dpolars_lf`). Vector functions (`ntile`, `percent_rank`,
`case_when`, `lag`, etc.) are translated internally to `polars`
expressions via `pl_<fn>_dplyr` helpers.

------------------------------------------------------------------------

## 1. Rows (`filter`, `arrange`, `slice`, `distinct`)

| `dplyr` function | `dpolars` equivalent | Polars implementation | Lazy | Notes |
|:---|:---|:---|:--:|:---|
| [`filter()`](https://dplyr.tidyverse.org/reference/filter.html) | [`filter()`](https://dplyr.tidyverse.org/reference/filter.html) | `$filter()` | Yes | Supports `.by` and [`group_by()`](https://dplyr.tidyverse.org/reference/group_by.html). |
| [`filter_out()`](https://dplyr.tidyverse.org/reference/filter.html) | [`filter_out()`](https://dplyr.tidyverse.org/reference/filter.html) | `$remove()` | Yes | Available for `dplyr >= 1.2.0`. |
| [`arrange()`](https://dplyr.tidyverse.org/reference/arrange.html) | [`arrange()`](https://dplyr.tidyverse.org/reference/arrange.html) | `$sort()` | Yes | Supports [`desc()`](https://dplyr.tidyverse.org/reference/desc.html). |
| [`distinct()`](https://dplyr.tidyverse.org/reference/distinct.html) | [`distinct()`](https://dplyr.tidyverse.org/reference/distinct.html) | `$unique()` | Yes | Preserves row order based on arguments. |
| [`slice()`](https://dplyr.tidyverse.org/reference/slice.html) | [`slice()`](https://dplyr.tidyverse.org/reference/slice.html) | `$join()` / `$filter()` / `$gather()` | Yes | 1-based indices; mixing positive and negative values or `.preserve = TRUE` errors. |
| [`slice_head()`](https://dplyr.tidyverse.org/reference/slice.html) | [`slice_head()`](https://dplyr.tidyverse.org/reference/slice.html) | `$head()` | Yes | Supports `by` and [`group_by()`](https://dplyr.tidyverse.org/reference/group_by.html). |
| [`slice_tail()`](https://dplyr.tidyverse.org/reference/slice.html) | [`slice_tail()`](https://dplyr.tidyverse.org/reference/slice.html) | `$tail()` | Yes | Supports `by` and [`group_by()`](https://dplyr.tidyverse.org/reference/group_by.html). |
| [`slice_sample()`](https://dplyr.tidyverse.org/reference/slice.html) | [`slice_sample()`](https://dplyr.tidyverse.org/reference/slice.html) | `$sample()` | No | `DataFrame` only; `weight_by` is unsupported. |
| [`slice_min()`](https://dplyr.tidyverse.org/reference/slice.html) | [`slice_min()`](https://dplyr.tidyverse.org/reference/slice.html) | [`rank()`](https://rdrr.io/r/base/rank.html) + `$filter()` + `$sort()` | Yes | Supports `n`, `prop`, `by`, `with_ties`, `na_rm`. |
| [`slice_max()`](https://dplyr.tidyverse.org/reference/slice.html) | [`slice_max()`](https://dplyr.tidyverse.org/reference/slice.html) | [`rank()`](https://rdrr.io/r/base/rank.html) + `$filter()` + `$sort()` | Yes | Supports `n`, `prop`, `by`, `with_ties`, `na_rm`. |

------------------------------------------------------------------------

## 2. Columns (`mutate`, `transmute`, `select`, `rename`, `relocate`, `pull`)

| `dplyr` function | `dpolars` equivalent | Polars implementation | Lazy | Notes |
|:---|:---|:---|:--:|:---|
| [`mutate()`](https://dplyr.tidyverse.org/reference/mutate.html) | [`mutate()`](https://dplyr.tidyverse.org/reference/mutate.html) | `$with_columns()` | Yes | Supports `.by`, `.keep`, `.before`, `.after`. |
| [`transmute()`](https://dplyr.tidyverse.org/reference/transmute.html) | [`transmute()`](https://dplyr.tidyverse.org/reference/transmute.html) | `mutate(.keep = "none")` + `$select()` | Yes | Preserves `...` column order and groups. |
| [`select()`](https://dplyr.tidyverse.org/reference/select.html) | [`select()`](https://dplyr.tidyverse.org/reference/select.html) | `$select()` | Yes | Compatible with `tidyselect` helpers. |
| [`relocate()`](https://dplyr.tidyverse.org/reference/relocate.html) | [`relocate()`](https://dplyr.tidyverse.org/reference/relocate.html) | `$select()` | Yes | Supports `.before` and `.after`. |
| [`rename()`](https://dplyr.tidyverse.org/reference/rename.html) | [`rename()`](https://dplyr.tidyverse.org/reference/rename.html) | `$rename()` | Yes | — |
| [`rename_with()`](https://dplyr.tidyverse.org/reference/rename.html) | [`rename_with()`](https://dplyr.tidyverse.org/reference/rename.html) | `$rename()` | Yes | — |
| [`pull()`](https://dplyr.tidyverse.org/reference/pull.html) | [`pull()`](https://dplyr.tidyverse.org/reference/pull.html) | `$get_column()` | Yes | Collects `LazyFrame` inputs to return an R vector. |

------------------------------------------------------------------------

## 3. Groups, Summaries, and Counts

| `dplyr` function | `dpolars` equivalent | Polars implementation | Lazy | Notes |
|:---|:---|:---|:--:|:---|
| [`group_by()`](https://dplyr.tidyverse.org/reference/group_by.html) | [`group_by()`](https://dplyr.tidyverse.org/reference/group_by.html) | `pl_grps` attribute | Yes | `.drop = FALSE` is unsupported; `maintain_order` is optional. |
| [`ungroup()`](https://dplyr.tidyverse.org/reference/group_by.html) | [`ungroup()`](https://dplyr.tidyverse.org/reference/group_by.html) | Removes group attributes | Yes | — |
| [`group_vars()`](https://dplyr.tidyverse.org/reference/group_data.html) | [`group_vars()`](https://dplyr.tidyverse.org/reference/group_data.html) | Reads `pl_grps` | Yes | — |
| [`group_keys()`](https://dplyr.tidyverse.org/reference/group_data.html) | [`group_keys()`](https://dplyr.tidyverse.org/reference/group_data.html) | `$group_by()$agg()` | Yes | — |
| [`group_split()`](https://dplyr.tidyverse.org/reference/group_split.html) | [`group_split()`](https://dplyr.tidyverse.org/reference/group_split.html) | `$partition_by()` | No | `DataFrame` only. |
| [`rowwise()`](https://dplyr.tidyverse.org/reference/rowwise.html) | [`rowwise()`](https://dplyr.tidyverse.org/reference/rowwise.html) | `grp_type = "rowwise"` attribute | Yes | Cannot be combined with [`group_by()`](https://dplyr.tidyverse.org/reference/group_by.html). |
| [`summarize()`](https://dplyr.tidyverse.org/reference/summarise.html) / [`summarise()`](https://dplyr.tidyverse.org/reference/summarise.html) | [`summarize()`](https://dplyr.tidyverse.org/reference/summarise.html) / [`summarise()`](https://dplyr.tidyverse.org/reference/summarise.html) | `$group_by()$agg()` / `$select()` | Yes | `.groups = "rowwise"` is unsupported. |
| [`reframe()`](https://dplyr.tidyverse.org/reference/reframe.html) | [`reframe()`](https://dplyr.tidyverse.org/reference/reframe.html) | `$group_by()$agg()` + `$explode()` | Yes | Allows multiple rows per group; always ungroups. |
| [`count()`](https://dplyr.tidyverse.org/reference/count.html) | [`count()`](https://dplyr.tidyverse.org/reference/count.html) | `$group_by()$len()` | Yes | `wt` is unsupported. |
| [`add_count()`](https://dplyr.tidyverse.org/reference/count.html) | [`add_count()`](https://dplyr.tidyverse.org/reference/count.html) | `pl$len()$over()` | Yes | `wt` is unsupported. |
| [`tally()`](https://dplyr.tidyverse.org/reference/count.html) | [`tally()`](https://dplyr.tidyverse.org/reference/count.html) | [`count()`](https://dplyr.tidyverse.org/reference/count.html) | Yes | `wt` is unsupported. |
| [`add_tally()`](https://dplyr.tidyverse.org/reference/count.html) | [`add_tally()`](https://dplyr.tidyverse.org/reference/count.html) | [`add_count()`](https://dplyr.tidyverse.org/reference/count.html) | Yes | `wt` is unsupported. |

------------------------------------------------------------------------

## 4. Joins and Binding

| `dplyr` function | `dpolars` equivalent | Polars implementation | Lazy | Notes |
|:---|:---|:---|:--:|:---|
| [`inner_join()`](https://dplyr.tidyverse.org/reference/mutate-joins.html) | [`inner_join()`](https://dplyr.tidyverse.org/reference/mutate-joins.html) | `$join(how = "inner")` | Yes | Supports `by` and [`join_by()`](https://dplyr.tidyverse.org/reference/join_by.html). |
| [`left_join()`](https://dplyr.tidyverse.org/reference/mutate-joins.html) | [`left_join()`](https://dplyr.tidyverse.org/reference/mutate-joins.html) | `$join(how = "left")` | Yes | — |
| [`right_join()`](https://dplyr.tidyverse.org/reference/mutate-joins.html) | [`right_join()`](https://dplyr.tidyverse.org/reference/mutate-joins.html) | `$join(how = "right")` | Yes | — |
| [`full_join()`](https://dplyr.tidyverse.org/reference/mutate-joins.html) | [`full_join()`](https://dplyr.tidyverse.org/reference/mutate-joins.html) | `$join(how = "full")` | Yes | — |
| [`semi_join()`](https://dplyr.tidyverse.org/reference/filter-joins.html) | [`semi_join()`](https://dplyr.tidyverse.org/reference/filter-joins.html) | `$join(how = "semi")` | Yes | — |
| [`anti_join()`](https://dplyr.tidyverse.org/reference/filter-joins.html) | [`anti_join()`](https://dplyr.tidyverse.org/reference/filter-joins.html) | `$join(how = "anti")` | Yes | — |
| [`cross_join()`](https://dplyr.tidyverse.org/reference/cross_join.html) | [`cross_join()`](https://dplyr.tidyverse.org/reference/cross_join.html) | `$join(how = "cross")` | Yes | — |
| [`bind_rows()`](https://dplyr.tidyverse.org/reference/bind_rows.html) | [`bind_rows_dpolars()`](https://paulesantos.github.io/dpolars/reference/bind_rows_dpolars.md) | `pl$concat(how = "diagonal_relaxed")` | Yes | [`dplyr::bind_rows()`](https://dplyr.tidyverse.org/reference/bind_rows.html) is not an S3 generic. |
| [`bind_cols()`](https://dplyr.tidyverse.org/reference/bind_cols.html) | [`bind_cols_dpolars()`](https://paulesantos.github.io/dpolars/reference/bind_cols_dpolars.md) | `pl$concat(how = "horizontal_extend")` | Yes | [`dplyr::bind_cols()`](https://dplyr.tidyverse.org/reference/bind_cols.html) is not an S3 generic. |

------------------------------------------------------------------------

## 5. Set Operations

| `dplyr` function | `dpolars` equivalent | Polars implementation | Lazy | Notes |
|:---|:---|:---|:--:|:---|
| [`union_all()`](https://dplyr.tidyverse.org/reference/setops.html) | [`union_all()`](https://dplyr.tidyverse.org/reference/setops.html) | `pl$concat(how = "vertical_relaxed")` | Yes | Aligns `y` column order to `x`. |
| [`union()`](https://generics.r-lib.org/reference/setops.html) | [`union()`](https://generics.r-lib.org/reference/setops.html) | `pl$concat()` + `$unique()` | Yes | Removes duplicates. |
| [`intersect()`](https://generics.r-lib.org/reference/setops.html) | [`intersect()`](https://generics.r-lib.org/reference/setops.html) | `$join(how = "semi", nulls_equal = TRUE)` + `$unique()` | Yes | Matches `NA` with `NA`. |
| [`setdiff()`](https://generics.r-lib.org/reference/setops.html) | [`setdiff()`](https://generics.r-lib.org/reference/setops.html) | `$join(how = "anti", nulls_equal = TRUE)` + `$unique()` | Yes | Rows in `x` not in `y`. |
| [`symdiff()`](https://dplyr.tidyverse.org/reference/setops.html) | [`symdiff()`](https://dplyr.tidyverse.org/reference/setops.html) | `concat(anti(x, y), anti(y, x))$unique()` | Yes | Symmetric difference without duplicates. |
| [`setequal()`](https://generics.r-lib.org/reference/setops.html) | [`setequal()`](https://generics.r-lib.org/reference/setops.html) | `anti` joins / `$equals()` | No | Requires calling [`collect()`](https://dplyr.tidyverse.org/reference/compute.html) on `LazyFrame` inputs first. |

------------------------------------------------------------------------

## 6. Selection and Column-wise / Row-wise Helpers

| `dplyr` function | `dpolars` equivalent | Polars implementation | Lazy | Notes |
|:---|:---|:---|:--:|:---|
| [`across()`](https://dplyr.tidyverse.org/reference/across.html) | [`across()`](https://dplyr.tidyverse.org/reference/across.html) | `unpack_across()` | Yes | [`where()`](https://tidyselect.r-lib.org/reference/where.html) does not see columns created in the same [`mutate()`](https://dplyr.tidyverse.org/reference/mutate.html). |
| [`if_any()`](https://dplyr.tidyverse.org/reference/across.html) | [`if_any()`](https://dplyr.tidyverse.org/reference/across.html) | `unpack_across()` + `pl$any_horizontal()` | Yes | `.names` is unsupported. |
| [`if_all()`](https://dplyr.tidyverse.org/reference/across.html) | [`if_all()`](https://dplyr.tidyverse.org/reference/across.html) | `unpack_across()` + `pl$all_horizontal()` | Yes | `.names` is unsupported. |
| [`pick()`](https://dplyr.tidyverse.org/reference/pick.html) | [`pick()`](https://dplyr.tidyverse.org/reference/pick.html) | `pl$struct()` | Yes | Useful with `n_distinct(pick(...))` and multi-column expressions. |
| [`c_across()`](https://dplyr.tidyverse.org/reference/c_across.html) | [`c_across()`](https://dplyr.tidyverse.org/reference/c_across.html) | `pl$concat_list()` | Yes | Requires [`rowwise()`](https://dplyr.tidyverse.org/reference/rowwise.html). |

------------------------------------------------------------------------

## 7. Vector and Window Functions (`R/funs-dplyr.R`)

| `dplyr` function | Internal `dpolars` helper | Polars implementation | Notes |
|:---|:---|:---|:---|
| [`between()`](https://dplyr.tidyverse.org/reference/between.html) | `pl_between_dplyr()` | `$is_between(closed = "both")` | — |
| [`case_match()`](https://dplyr.tidyverse.org/reference/case_match.html) | `pl_case_match_dplyr()` | `pl$when(...)$then(...)$otherwise(...)` | — |
| [`case_when()`](https://dplyr.tidyverse.org/reference/case-and-replace-when.html) | `pl_case_when_dplyr()` | `pl$when(...)$then(...)$otherwise(...)` | — |
| [`coalesce()`](https://dplyr.tidyverse.org/reference/coalesce.html) | `pl_coalesce_dplyr()` | `pl$coalesce()` | — |
| [`consecutive_id()`](https://dplyr.tidyverse.org/reference/consecutive_id.html) | `pl_consecutive_id_dplyr()` | `pl$struct(...)$rle_id() + 1` | — |
| [`cumall()`](https://dplyr.tidyverse.org/reference/cumall.html) | `pl_cumall_dplyr()` | `has_false`/`has_na` with `$cum_max()` | Three-valued `NA` logic. |
| [`cumany()`](https://dplyr.tidyverse.org/reference/cumall.html) | `pl_cumany_dplyr()` | `has_true`/`has_na` with `$cum_max()` | Three-valued `NA` logic. |
| [`cume_dist()`](https://dplyr.tidyverse.org/reference/percent_rank.html) | `pl_cume_dist_dplyr()` | `$rank(method = "max") / n_valid` | `NA`/`NaN` stay missing. |
| [`cummean()`](https://dplyr.tidyverse.org/reference/cumall.html) | `pl_cummean_dplyr()` | `$cum_sum() / pl$int_range(1, pl$len() + 1)` | Propagates `NA`. |
| [`dense_rank()`](https://dplyr.tidyverse.org/reference/row_number.html) | `pl_dense_rank_dplyr()` | `$rank(method = "dense")` | — |
| [`desc()`](https://dplyr.tidyverse.org/reference/desc.html) | `pl_desc_dplyr()` | `-$rank(method = "dense")` | `NA`/`NaN` sorted last. |
| [`first()`](https://dplyr.tidyverse.org/reference/nth.html) | `pl_first_dplyr()` | `pl_nth_dplyr(x, 1L)` | Supports `order_by`, `default`, `na_rm`. |
| [`if_else()`](https://dplyr.tidyverse.org/reference/if_else.html) | `pl_ifelse()` | `pl$when()$then()$otherwise()` | Supports `missing`. |
| [`lag()`](https://dplyr.tidyverse.org/reference/lead-lag.html) | `pl_lag_dplyr()` | `$shift(n)` | Supports `default`, `order_by`. |
| [`last()`](https://dplyr.tidyverse.org/reference/nth.html) | `pl_last_dplyr()` | `pl_nth_dplyr(x, -1L)` | Supports `order_by`, `default`, `na_rm`. |
| [`lead()`](https://dplyr.tidyverse.org/reference/lead-lag.html) | `pl_lead_dplyr()` | `$shift(-n)` | Supports `default`, `order_by`. |
| [`min_rank()`](https://dplyr.tidyverse.org/reference/row_number.html) | `pl_min_rank_dplyr()` | `$rank(method = "min")` | — |
| [`n()`](https://dplyr.tidyverse.org/reference/context.html) | `pl_n_dplyr()` | `pl$len()` | — |
| [`n_distinct()`](https://dplyr.tidyverse.org/reference/n_distinct.html) | `pl_n_distinct_dplyr()` | `pl$struct(...)$n_unique()` | Supports `na.rm`. |
| [`na_if()`](https://dplyr.tidyverse.org/reference/na_if.html) | `pl_na_if_dplyr()` | `pl$when(x == y)$then(NA)$otherwise(x)` | — |
| [`near()`](https://dplyr.tidyverse.org/reference/near.html) | `pl_near_dplyr()` | `(x - y)$abs() < tol` | — |
| [`nth()`](https://dplyr.tidyverse.org/reference/nth.html) | `pl_nth_dplyr()` | `$get(index, null_on_oob = TRUE)` | Supports `order_by`, `default`, `na_rm`. |
| [`ntile()`](https://dplyr.tidyverse.org/reference/ntile.html) | `pl_ntile_dplyr()` | `((r * n) / len)$floor() + 1` | Accepts `ntile(n)` and `ntile(x, n)`. |
| [`percent_rank()`](https://dplyr.tidyverse.org/reference/percent_rank.html) | `pl_percent_rank_dplyr()` | `($rank(method = "min") - 1) / (n_valid - 1)` | `NA`/`NaN` stay missing. |
| [`recode_values()`](https://dplyr.tidyverse.org/reference/recode-and-replace-values.html) | `pl_recode_values_dplyr()` | `$replace_strict()` | `unmatched` and `ptype` are unsupported. |
| [`replace_values()`](https://dplyr.tidyverse.org/reference/recode-and-replace-values.html) | `pl_replace_values_dplyr()` | `$replace()` | — |
| [`replace_when()`](https://dplyr.tidyverse.org/reference/case-and-replace-when.html) | `pl_replace_when_dplyr()` | `pl$when(...)$then(...)$otherwise(x)` | — |
| [`row_number()`](https://dplyr.tidyverse.org/reference/row_number.html) | `pl_row_number_dplyr()` | `pl$int_range()` / `$rank(method = "ordinal")` | — |
| [`when_all()`](https://dplyr.tidyverse.org/reference/when-any-all.html) | `pl_when_all_dplyr()` | `pl$all_horizontal()` | `na_rm` and `size` are unsupported. |
| [`when_any()`](https://dplyr.tidyverse.org/reference/when-any-all.html) | `pl_when_any_dplyr()` | `pl$any_horizontal()` | `na_rm` and `size` are unsupported. |

------------------------------------------------------------------------

## 8. Row Mutation Verbs (`rows_*`)

| `dplyr` function | `dpolars` equivalent | Polars implementation | Lazy | Notes |
|:---|:---|:---|:--:|:---|
| [`rows_append()`](https://dplyr.tidyverse.org/reference/rows.html) | [`rows_append()`](https://dplyr.tidyverse.org/reference/rows.html) | `pl$concat(how = "diagonal_relaxed")` | Yes | Validates that columns in `y` exist in `x`. |
| [`rows_insert()`](https://dplyr.tidyverse.org/reference/rows.html) | [`rows_insert()`](https://dplyr.tidyverse.org/reference/rows.html) | `anti` join + `pl$concat()` | Yes\* | On `LazyFrame`, use `conflict = "ignore"`. |
| [`rows_update()`](https://dplyr.tidyverse.org/reference/rows.html) | [`rows_update()`](https://dplyr.tidyverse.org/reference/rows.html) | `left` join + `pl$when()$then()$otherwise()` | Yes\* | On `LazyFrame`, use `unmatched = "ignore"`. |
| [`rows_patch()`](https://dplyr.tidyverse.org/reference/rows.html) | [`rows_patch()`](https://dplyr.tidyverse.org/reference/rows.html) | `left` join + fills only `NA` values | Yes\* | On `LazyFrame`, use `unmatched = "ignore"`. |
| [`rows_upsert()`](https://dplyr.tidyverse.org/reference/rows.html) | [`rows_upsert()`](https://dplyr.tidyverse.org/reference/rows.html) | [`rows_update()`](https://dplyr.tidyverse.org/reference/rows.html) + `anti` join + `pl$concat()` | Yes | Updates matching keys and inserts new rows. |
| [`rows_delete()`](https://dplyr.tidyverse.org/reference/rows.html) | [`rows_delete()`](https://dplyr.tidyverse.org/reference/rows.html) | `anti` join (`nulls_equal = TRUE`) | Yes\* | On `LazyFrame`, use `unmatched = "ignore"`. |

------------------------------------------------------------------------

## 9. Out-of-Scope `dplyr` Functions (14)

These functions are not currently implemented because they execute
arbitrary R code per group or return nested R data frames:

- **Group iteration / nesting**: `group_map`, `group_modify`,
  `group_walk`, `group_nest`, `group_trim`, `nest_by`, `nest_join`
- **Context / ordering / display**: `glimpse`, `order_by`, `with_order`,
  `cur_column`, `cur_group`, `cur_group_id`, `cur_group_rows`
