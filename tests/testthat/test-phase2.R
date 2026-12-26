test_that("ranking and cumulative helpers match dplyr", {
  df <- tibble::tibble(
    x = c(10, 20, 20, 30, NA),
    b_any = c(FALSE, NA, TRUE, FALSE, NA),
    b_all = c(TRUE, NA, FALSE, TRUE, NA)
  )
  pl_df <- as_dpolars_df(df)
  pl_lf <- as_dpolars_lf(df)

  res_df <- pl_df |>
    mutate(
      pr = percent_rank(x),
      cd = cume_dist(x),
      nt = ntile(x, 2),
      cm = cummean(x),
      ca = cumany(b_any),
      cl = cumall(b_all)
    ) |>
    as_tibble()

  res_lf <- pl_lf |>
    mutate(
      pr = percent_rank(x),
      cd = cume_dist(x),
      nt = ntile(x, 2),
      cm = cummean(x),
      ca = cumany(b_any),
      cl = cumall(b_all)
    ) |>
    collect() |>
    as_tibble()

  expected <- df |>
    mutate(
      pr = percent_rank(x),
      cd = cume_dist(x),
      nt = ntile(x, 2),
      cm = cummean(x),
      ca = cumany(b_any),
      cl = cumall(b_all)
    )

  expect_equal(res_df, expected)
  expect_equal(res_lf, expected)
})

test_that("reframe returns ungrouped multi-row results", {
  df <- tibble::tibble(g = c("a", "a", "b", "b"), x = c(1, 3, 2, 4))
  pl_df <- as_dpolars_df(df)
  pl_lf <- as_dpolars_lf(df)

  out <- pl_df |>
    group_by(g) |>
    reframe(vals = unique(x))

  expect_equal(group_vars(out), character(0))
  expect_equal(
    out |> arrange(g, vals) |> as_tibble(),
    df |> group_by(g) |> reframe(vals = unique(x)) |> arrange(g, vals)
  )
  expect_equal(
    pl_lf |> reframe(vals = unique(x), .by = g) |> collect() |> arrange(g, vals) |> as_tibble(),
    df |> reframe(vals = unique(x), .by = g) |> arrange(g, vals)
  )
})

test_that("pick and c_across work in translated expressions", {
  df <- tibble::tibble(a = c(1, 1, 2), b = c(10, 10, 20), c = c(5, 6, 7))
  pl_df <- as_dpolars_df(df)

  expect_equal(
    pl_df |> summarize(nd = n_distinct(pick(a, b))) |> as_tibble(),
    df |> summarize(nd = n_distinct(pick(a, b)))
  )
  expect_equal(
    pl_df |> rowwise() |> mutate(s = sum(c_across(a:c))) |> ungroup() |> as_tibble(),
    df |> rowwise() |> mutate(s = sum(c_across(a:c))) |> ungroup()
  )
  expect_error(pl_df |> mutate(s = c_across(a:c)))
})
