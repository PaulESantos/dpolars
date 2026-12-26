test_that("transmute matches dplyr (eager and lazy)", {
  df <- tibble::tibble(g = c("a", "a", "b"), x = 1:3, y = c(10, 20, 30))
  pl_df <- as_dpolars_df(df)
  pl_lf <- as_dpolars_lf(df)

  expect_equal(
    pl_df |> transmute(z = x + y, x) |> as_tibble(),
    df |> transmute(z = x + y, x)
  )
  expect_equal(
    pl_lf |> transmute(z = x + y, x) |> collect() |> as_tibble(),
    df |> transmute(z = x + y, x)
  )
  expect_equal(
    pl_df |> group_by(g) |> transmute(z = x + mean(y)) |> ungroup() |> as_tibble(),
    df |> group_by(g) |> transmute(z = x + mean(y)) |> ungroup()
  )
})

test_that("add_tally matches dplyr", {
  df <- tibble::tibble(g = c("a", "a", "b"), x = 1:3)
  pl_df <- as_dpolars_df(df)
  pl_lf <- as_dpolars_lf(df)

  expect_equal(
    pl_df |> add_tally() |> as_tibble(),
    df |> add_tally()
  )
  expect_equal(
    pl_df |> group_by(g) |> add_tally(name = "cnt") |> ungroup() |> as_tibble(),
    df |> group_by(g) |> add_tally(name = "cnt") |> ungroup()
  )
  expect_equal(
    pl_lf |> group_by(g) |> add_tally(name = "cnt") |> collect() |> ungroup() |> as_tibble(),
    df |> group_by(g) |> add_tally(name = "cnt") |> ungroup()
  )
})

test_that("if_any and if_all match dplyr", {
  df <- tibble::tibble(a = c(1, 5, NA, 2), b = c(4, 6, 7, NA))
  pl_df <- as_dpolars_df(df)
  pl_lf <- as_dpolars_lf(df)

  expect_equal(
    pl_df |> filter(if_any(c(a, b), ~ .x > 4)) |> as_tibble(),
    df |> filter(if_any(c(a, b), ~ .x > 4))
  )
  expect_equal(
    pl_lf |> filter(if_any(c(a, b), ~ .x > 4)) |> collect() |> as_tibble(),
    df |> filter(if_any(c(a, b), ~ .x > 4))
  )
  expect_equal(
    pl_df |> filter(if_all(c(a, b), ~ .x > 2)) |> as_tibble(),
    df |> filter(if_all(c(a, b), ~ .x > 2))
  )
})

test_that("slice, slice_min, and slice_max match dplyr", {
  df <- tibble::tibble(
    g = c("a", "a", "a", "b", "b"),
    x = c(3, 1, 1, 5, NA)
  )
  pl_df <- as_dpolars_df(df)
  pl_lf <- as_dpolars_lf(df)

  expect_equal(
    pl_df |> slice(1, 3) |> as_tibble(),
    df |> slice(1, 3)
  )
  expect_equal(
    pl_df |> slice(-1, -4) |> as_tibble(),
    df |> slice(-1, -4)
  )
  expect_equal(
    pl_lf |> slice(-1) |> collect() |> as_tibble(),
    df |> slice(-1)
  )
  expect_equal(
    pl_df |> slice_min(x, n = 1, with_ties = TRUE) |> as_tibble(),
    df |> slice_min(x, n = 1, with_ties = TRUE)
  )
  expect_equal(
    pl_df |> slice_max(x, n = 1, with_ties = FALSE) |> as_tibble(),
    df |> slice_max(x, n = 1, with_ties = FALSE)
  )
  expect_equal(
    pl_lf |> slice_min(x, n = 1, with_ties = TRUE) |> collect() |> as_tibble(),
    df |> slice_min(x, n = 1, with_ties = TRUE)
  )
})
