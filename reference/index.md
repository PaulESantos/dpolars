# Package index

## Data frame verbs

### Rows

Verbs that principally operate on rows.

- [`arrange(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/arrange.dpolars_df.md)
  : Order rows using column values
- [`distinct(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/distinct.dpolars_df.md)
  [`distinct(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/distinct.dpolars_df.md)
  [`duplicated_rows_dpolars()`](https://paulesantos.github.io/dpolars/reference/distinct.dpolars_df.md)
  : Remove or keep only duplicated rows in a Data/LazyFrame
- [`filter(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/filter.dpolars_df.md)
  [`filter(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/filter.dpolars_df.md)
  [`filter_out(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/filter.dpolars_df.md)
  [`filter_out(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/filter.dpolars_df.md)
  : Keep or drop rows that match a condition
- [`slice(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/slice.dpolars_df.md)
  [`slice(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/slice.dpolars_df.md)
  : Subset rows using their positions
- [`slice_tail(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/slice_tail.dpolars_df.md)
  [`slice_tail(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/slice_tail.dpolars_df.md)
  [`slice_head(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/slice_tail.dpolars_df.md)
  [`slice_head(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/slice_tail.dpolars_df.md)
  [`slice_sample(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/slice_tail.dpolars_df.md)
  : Subset rows of a Data/LazyFrame
- [`slice_min(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/slice_min.dpolars_df.md)
  [`slice_min(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/slice_min.dpolars_df.md)
  [`slice_max(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/slice_min.dpolars_df.md)
  [`slice_max(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/slice_min.dpolars_df.md)
  : Select rows with the lowest or highest values of a variable

### Columns

Verbs that principally operate on columns.

- [`mutate(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/mutate.dpolars_df.md)
  [`mutate(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/mutate.dpolars_df.md)
  : Create, modify, and delete columns
- [`transmute(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/transmute.dpolars_df.md)
  [`transmute(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/transmute.dpolars_df.md)
  : Create, modify, and delete columns, keeping only new ones
- [`pull(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/pull.dpolars_df.md)
  [`pull(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/pull.dpolars_df.md)
  : Extract a variable of a Data/LazyFrame
- [`relocate(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/relocate.dpolars_df.md)
  [`relocate(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/relocate.dpolars_df.md)
  : Change column order
- [`rename(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/rename.dpolars_df.md)
  [`rename(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/rename.dpolars_df.md)
  [`rename_with(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/rename.dpolars_df.md)
  [`rename_with(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/rename.dpolars_df.md)
  : Rename columns
- [`select(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/select.dpolars_df.md)
  [`select(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/select.dpolars_df.md)
  : Select columns from a Data/LazyFrame

### Groups

Verbs that principally operate on groups of rows.

- [`count(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/count.dpolars_df.md)
  [`tally(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/count.dpolars_df.md)
  [`count(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/count.dpolars_df.md)
  [`tally(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/count.dpolars_df.md)
  [`add_count(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/count.dpolars_df.md)
  [`add_count(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/count.dpolars_df.md)
  [`add_tally.dpolars_df()`](https://paulesantos.github.io/dpolars/reference/count.dpolars_df.md)
  [`add_tally.dpolars_lf()`](https://paulesantos.github.io/dpolars/reference/count.dpolars_df.md)
  : Count the observations in each group
- [`group_by(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/group_by.dpolars_df.md)
  [`ungroup(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/group_by.dpolars_df.md)
  [`group_by(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/group_by.dpolars_df.md)
  [`ungroup(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/group_by.dpolars_df.md)
  : Group by one or more variables
- [`group_vars(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/group_vars.dpolars_df.md)
  [`group_vars(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/group_vars.dpolars_df.md)
  [`group_keys(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/group_vars.dpolars_df.md)
  [`group_keys(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/group_vars.dpolars_df.md)
  : Grouping metadata
- [`group_split(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/group_split.dpolars_df.md)
  : Grouping metadata
- [`rowwise(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/rowwise.dpolars_df.md)
  [`rowwise(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/rowwise.dpolars_df.md)
  : Group input by rows
- [`summarize(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/summarize.dpolars_df.md)
  [`summarise(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/summarize.dpolars_df.md)
  [`summarize(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/summarize.dpolars_df.md)
  [`summarise(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/summarize.dpolars_df.md)
  : Summarize each group down to one row
- [`reframe(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/reframe.dpolars_df.md)
  [`reframe(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/reframe.dpolars_df.md)
  : Transform each group to an arbitrary number of rows

### Data frames

Verbs that principally operate on pairs of Polars DataFrames or
LazyFrames.

- [`bind_cols_dpolars()`](https://paulesantos.github.io/dpolars/reference/bind_cols_dpolars.md)
  : Append multiple Data/LazyFrames next to each other
- [`bind_rows_dpolars()`](https://paulesantos.github.io/dpolars/reference/bind_rows_dpolars.md)
  : Stack multiple Data/LazyFrames on top of each other
- [`union_all(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/setops_polars.md)
  [`union_all(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/setops_polars.md)
  [`union(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/setops_polars.md)
  [`union(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/setops_polars.md)
  [`intersect(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/setops_polars.md)
  [`intersect(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/setops_polars.md)
  [`setdiff(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/setops_polars.md)
  [`setdiff(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/setops_polars.md)
  [`symdiff(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/setops_polars.md)
  [`symdiff(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/setops_polars.md)
  [`setequal(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/setops_polars.md)
  [`setequal(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/setops_polars.md)
  : Set operations for Polars Data/LazyFrames
- [`rows_append(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/rows_polars.md)
  [`rows_append(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/rows_polars.md)
  [`rows_insert(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/rows_polars.md)
  [`rows_insert(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/rows_polars.md)
  [`rows_delete(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/rows_polars.md)
  [`rows_delete(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/rows_polars.md)
  [`rows_update(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/rows_polars.md)
  [`rows_update(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/rows_polars.md)
  [`rows_patch(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/rows_polars.md)
  [`rows_patch(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/rows_polars.md)
  [`rows_upsert(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/rows_polars.md)
  [`rows_upsert(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/rows_polars.md)
  : Manipulate individual rows of Polars Data/LazyFrames
- [`left_join(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/mutating-joins.md)
  [`right_join(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/mutating-joins.md)
  [`full_join(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/mutating-joins.md)
  [`inner_join(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/mutating-joins.md)
  [`left_join(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/mutating-joins.md)
  [`right_join(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/mutating-joins.md)
  [`full_join(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/mutating-joins.md)
  [`inner_join(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/mutating-joins.md)
  : Mutating joins
- [`semi_join(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/semi_join.dpolars_df.md)
  [`anti_join(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/semi_join.dpolars_df.md)
  [`semi_join(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/semi_join.dpolars_df.md)
  [`anti_join(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/semi_join.dpolars_df.md)
  : Filtering joins
- [`cross_join(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/cross_join.dpolars_df.md)
  [`cross_join(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/cross_join.dpolars_df.md)
  : Cross join

## Lazy execution & inspection

Functions to execute, inspect, and convert Polars DataFrames and
LazyFrames.

- [`compute(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/compute.dpolars_lf.md)
  [`collect(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/compute.dpolars_lf.md)
  : Run computations on a LazyFrame
- [`explain(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/explain.dpolars_lf.md)
  : Show the optimized and non-optimized query plans
- [`show_query(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/show_query.dpolars_df.md)
  [`show_query(`*`<dpolars_lf>`*`)`](https://paulesantos.github.io/dpolars/reference/show_query.dpolars_df.md)
  : Show the polars code equivalent to the dpolars pipeline
- [`summary(`*`<dpolars_df>`*`)`](https://paulesantos.github.io/dpolars/reference/summary.dpolars_df.md)
  : Summary statistics for a Polars DataFrame

## Polars utilities & options

Helper functions, re-exports from `polars`, and global options.

- [`as_dpolars_df()`](https://paulesantos.github.io/dpolars/reference/as_dpolars_df.md)
  [`as_dpolars_lf()`](https://paulesantos.github.io/dpolars/reference/as_dpolars_df.md)
  [`is_dpolars_df()`](https://paulesantos.github.io/dpolars/reference/as_dpolars_df.md)
  [`is_dpolars_lf()`](https://paulesantos.github.io/dpolars/reference/as_dpolars_df.md)
  :

  Convert or test `dpolars` frames

- [`partition_by_dpolars()`](https://paulesantos.github.io/dpolars/reference/partition_by_dpolars.md)
  **\[experimental\]** : Helper functions to export data as a
  partitioned output

- [`reexports`](https://paulesantos.github.io/dpolars/reference/reexports.md)
  [`as_polars_df`](https://paulesantos.github.io/dpolars/reference/reexports.md)
  [`as_polars_lf`](https://paulesantos.github.io/dpolars/reference/reexports.md)
  [`is_polars_lf`](https://paulesantos.github.io/dpolars/reference/reexports.md)
  [`is_polars_df`](https://paulesantos.github.io/dpolars/reference/reexports.md)
  [`is_polars_expr`](https://paulesantos.github.io/dpolars/reference/reexports.md)
  : Objects exported from other packages

- [`dpolars_options`](https://paulesantos.github.io/dpolars/reference/dpolars_options.md)
  :

  `dpolars` global options

- [`.dp`](https://paulesantos.github.io/dpolars/reference/dot-dp.md) :
  Get dpolars function translation without loading their original
  package
