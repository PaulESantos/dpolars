# Changelog

## dpolars 0.1.0

- Initial package scaffold derived from the `dplyr` core of `tidypolars`
  (0.20.0.9000, MIT License).
- Excluded non-`dplyr` modules (`tidyr`, `stringr`, `lubridate`, and
  file I/O helpers) to keep the scope focused on `dplyr`.

### New `dplyr` functions implemented

#### Phase 1 — Daily use

- [`transmute()`](https://dplyr.tidyverse.org/reference/transmute.html)
  for `DataFrame` and `LazyFrame` (reusing `mutate(.keep = "none")` and
  preserving `dplyr` column ordering).
- [`add_tally()`](https://dplyr.tidyverse.org/reference/count.html) for
  `DataFrame` and `LazyFrame` (reusing
  [`add_count()`](https://dplyr.tidyverse.org/reference/count.html)).
- [`if_any()`](https://dplyr.tidyverse.org/reference/across.html) and
  [`if_all()`](https://dplyr.tidyverse.org/reference/across.html) inside
  the expression translator via `unpack_across()` and Polars horizontal
  boolean reductions.
- [`slice()`](https://dplyr.tidyverse.org/reference/slice.html),
  [`slice_min()`](https://dplyr.tidyverse.org/reference/slice.html), and
  [`slice_max()`](https://dplyr.tidyverse.org/reference/slice.html) for
  `DataFrame` and `LazyFrame` (including grouping via
  [`group_by()`](https://dplyr.tidyverse.org/reference/group_by.html) /
  `by` / `.by`, ties, and `NA`/`NaN` handling).

#### Phase 2 — Window, ranking, and summary helpers

- Vector functions in `funs-dplyr.R`:
  [`ntile()`](https://dplyr.tidyverse.org/reference/ntile.html),
  [`percent_rank()`](https://dplyr.tidyverse.org/reference/percent_rank.html),
  [`cume_dist()`](https://dplyr.tidyverse.org/reference/percent_rank.html),
  [`cummean()`](https://dplyr.tidyverse.org/reference/cumall.html),
  [`cumany()`](https://dplyr.tidyverse.org/reference/cumall.html), and
  [`cumall()`](https://dplyr.tidyverse.org/reference/cumall.html) (with
  `NA` / `NaN` semantics matching `dplyr`).
- [`reframe()`](https://dplyr.tidyverse.org/reference/reframe.html) for
  `DataFrame` and `LazyFrame` (always returning an ungrouped result and
  supporting multi-row group outputs).
- [`pick()`](https://dplyr.tidyverse.org/reference/pick.html)
  (`pl$struct`) and
  [`c_across()`](https://dplyr.tidyverse.org/reference/c_across.html)
  (`pl$concat_list` in
  [`rowwise()`](https://dplyr.tidyverse.org/reference/rowwise.html)
  context) in the expression translator.

#### Phase 3 — Set operations

- [`union()`](https://generics.r-lib.org/reference/setops.html),
  [`union_all()`](https://dplyr.tidyverse.org/reference/setops.html),
  [`intersect()`](https://generics.r-lib.org/reference/setops.html),
  [`setdiff()`](https://generics.r-lib.org/reference/setops.html),
  [`symdiff()`](https://dplyr.tidyverse.org/reference/setops.html), and
  [`setequal()`](https://generics.r-lib.org/reference/setops.html) for
  Polars `DataFrame` and `LazyFrame`
  ([`setequal()`](https://generics.r-lib.org/reference/setops.html)
  requires collecting `LazyFrame` inputs first).

#### Architecture & conflict-free design

- Introduced dedicated `dpolars_df` / `dpolars_lf` classes via
  [`as_dpolars_df()`](https://paulesantos.github.io/dpolars/reference/as_dpolars_df.md)
  /
  [`as_dpolars_lf()`](https://paulesantos.github.io/dpolars/reference/as_dpolars_df.md)
  and
  [`is_dpolars_df()`](https://paulesantos.github.io/dpolars/reference/as_dpolars_df.md)
  /
  [`is_dpolars_lf()`](https://paulesantos.github.io/dpolars/reference/as_dpolars_df.md)
  for zero S3 or masking conflicts with `dplyr`, `polars`, and
  `tidypolars`.
- Rebranded internal helpers and options (`dpolars_options`, `.dp`,
  [`bind_rows_dpolars()`](https://paulesantos.github.io/dpolars/reference/bind_rows_dpolars.md),
  [`bind_cols_dpolars()`](https://paulesantos.github.io/dpolars/reference/bind_cols_dpolars.md),
  [`duplicated_rows_dpolars()`](https://paulesantos.github.io/dpolars/reference/distinct.dpolars_df.md),
  [`partition_by_dpolars()`](https://paulesantos.github.io/dpolars/reference/partition_by_dpolars.md)).
- Added a `tidyverse`-style startup banner in `R/zzz.R` (silenceable
  with `options(dpolars.quiet = TRUE)` or
  [`suppressPackageStartupMessages()`](https://rdrr.io/r/base/message.html)).

#### Phase 4 — Row mutation verbs

- [`rows_append()`](https://dplyr.tidyverse.org/reference/rows.html),
  [`rows_insert()`](https://dplyr.tidyverse.org/reference/rows.html),
  [`rows_update()`](https://dplyr.tidyverse.org/reference/rows.html),
  [`rows_patch()`](https://dplyr.tidyverse.org/reference/rows.html),
  [`rows_upsert()`](https://dplyr.tidyverse.org/reference/rows.html),
  and [`rows_delete()`](https://dplyr.tidyverse.org/reference/rows.html)
  for Polars `DataFrame` and `LazyFrame`. On `LazyFrame`, use
  `conflict = "ignore"` / `unmatched = "ignore"` (or call
  [`collect()`](https://dplyr.tidyverse.org/reference/compute.html)
  first).
