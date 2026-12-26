# dpolars 0.1.0

* Initial package scaffold derived from the `dplyr` core of `tidypolars`
  (0.20.0.9000, MIT License).
* Excluded non-`dplyr` modules (`tidyr`, `stringr`, `lubridate`, and file I/O
  helpers) to keep the scope focused on `dplyr`.

## New `dplyr` functions implemented

### Phase 1 — Daily use
* `transmute()` for `DataFrame` and `LazyFrame` (reusing `mutate(.keep = "none")`
  and preserving `dplyr` column ordering).
* `add_tally()` for `DataFrame` and `LazyFrame` (reusing `add_count()`).
* `if_any()` and `if_all()` inside the expression translator via `unpack_across()`
  and Polars horizontal boolean reductions.
* `slice()`, `slice_min()`, and `slice_max()` for `DataFrame` and `LazyFrame`
  (including grouping via `group_by()` / `by` / `.by`, ties, and `NA`/`NaN`
  handling).

### Phase 2 — Window, ranking, and summary helpers
* Vector functions in `funs-dplyr.R`: `ntile()`, `percent_rank()`, `cume_dist()`,
  `cummean()`, `cumany()`, and `cumall()` (with `NA` / `NaN` semantics matching
  `dplyr`).
* `reframe()` for `DataFrame` and `LazyFrame` (always returning an ungrouped
  result and supporting multi-row group outputs).
* `pick()` (`pl$struct`) and `c_across()` (`pl$concat_list` in `rowwise()`
  context) in the expression translator.

### Phase 3 — Set operations
* `union()`, `union_all()`, `intersect()`, `setdiff()`, `symdiff()`, and
  `setequal()` for Polars `DataFrame` and `LazyFrame` (`setequal()` requires
  collecting `LazyFrame` inputs first).

### Architecture & conflict-free design
* Introduced dedicated `dpolars_df` / `dpolars_lf` classes via
  `as_dpolars_df()` / `as_dpolars_lf()` and `is_dpolars_df()` / `is_dpolars_lf()`
  for zero S3 or masking conflicts with `dplyr`, `polars`, and `tidypolars`.
* Rebranded internal helpers and options (`dpolars_options`, `.dp`,
  `bind_rows_dpolars()`, `bind_cols_dpolars()`, `duplicated_rows_dpolars()`,
  `partition_by_dpolars()`).
* Added a `tidyverse`-style startup banner in `R/zzz.R` (silenceable with
  `options(dpolars.quiet = TRUE)` or `suppressPackageStartupMessages()`).

### Phase 4 — Row mutation verbs
* `rows_append()`, `rows_insert()`, `rows_update()`, `rows_patch()`,
  `rows_upsert()`, and `rows_delete()` for Polars `DataFrame` and `LazyFrame`.
  On `LazyFrame`, use `conflict = "ignore"` / `unmatched = "ignore"` (or call
  `collect()` first).
