test_that("rows_* verbs match dplyr (eager and lazy)", {
  df <- tibble::tibble(a = 1:3, b = c("x", "y", NA))
  pl_df <- as_dpolars_df(df)
  pl_lf <- as_dpolars_lf(df)

  # rows_append
  y_app <- tibble::tibble(a = 4:5, b = c("z", "w"))
  expect_equal(
    rows_append(pl_df, as_dpolars_df(y_app)) |> as_tibble(),
    rows_append(df, y_app)
  )
  expect_equal(
    rows_append(pl_lf, as_dpolars_lf(y_app)) |> collect() |> as_tibble(),
    rows_append(df, y_app)
  )

  # rows_insert
  y_ins <- tibble::tibble(a = c(3L, 4L), b = c("dup", "new"))
  expect_error(rows_insert(pl_df, as_dpolars_df(y_ins), by = "a"))
  expect_equal(
    rows_insert(pl_df, as_dpolars_df(y_ins), by = "a", conflict = "ignore") |> as_tibble(),
    rows_insert(df, y_ins, by = "a", conflict = "ignore")
  )
  expect_equal(
    rows_insert(pl_lf, as_dpolars_lf(y_ins), by = "a", conflict = "ignore") |> collect() |> as_tibble(),
    rows_insert(df, y_ins, by = "a", conflict = "ignore")
  )
  expect_error(rows_insert(pl_lf, as_dpolars_lf(y_ins), by = "a"))

  # rows_update
  y_upd <- tibble::tibble(a = c(2L, 3L), b = c("Y", "Z"))
  expect_equal(
    rows_update(pl_df, as_dpolars_df(y_upd), by = "a") |> as_tibble(),
    rows_update(df, y_upd, by = "a")
  )
  expect_equal(
    rows_update(pl_lf, as_dpolars_lf(y_upd), by = "a", unmatched = "ignore") |> collect() |> as_tibble(),
    rows_update(df, y_upd, by = "a", unmatched = "ignore")
  )

  # rows_patch (only fills NA)
  y_pat <- tibble::tibble(a = c(2L, 3L), b = c("Y", "Z"))
  expect_equal(
    rows_patch(pl_df, as_dpolars_df(y_pat), by = "a") |> as_tibble(),
    rows_patch(df, y_pat, by = "a")
  )

  # rows_upsert
  y_ups <- tibble::tibble(a = c(2L, 4L), b = c("Y", "W"))
  expect_equal(
    rows_upsert(pl_df, as_dpolars_df(y_ups), by = "a") |> as_tibble(),
    rows_upsert(df, y_ups, by = "a")
  )
  expect_equal(
    rows_upsert(pl_lf, as_dpolars_lf(y_ups), by = "a") |> collect() |> as_tibble(),
    rows_upsert(df, y_ups, by = "a")
  )

  # rows_delete
  y_del <- tibble::tibble(a = c(2L))
  expect_equal(
    rows_delete(pl_df, as_dpolars_df(y_del), by = "a") |> as_tibble(),
    rows_delete(df, y_del, by = "a")
  )
  expect_equal(
    rows_delete(pl_lf, as_dpolars_lf(y_del), by = "a", unmatched = "ignore") |> collect() |> as_tibble(),
    rows_delete(df, y_del, by = "a", unmatched = "ignore")
  )
})
