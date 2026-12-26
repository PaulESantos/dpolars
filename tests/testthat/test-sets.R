test_that("set operations match dplyr", {
  df1 <- tibble::tibble(x = c(1, 2, 2, NA), y = c("a", "b", "b", "z"))
  df2 <- tibble::tibble(y = c("b", "c", "z"), x = c(2, 3, NA))

  pl1 <- as_dpolars_df(df1)
  pl2 <- as_dpolars_df(df2)
  lf1 <- as_dpolars_lf(df1)
  lf2 <- as_dpolars_lf(df2)

  expect_equal(
    union_all(pl1, pl2) |> as_tibble(),
    dplyr::union_all(df1, df2)
  )
  expect_equal(
    union(pl1, pl2) |> as_tibble(),
    dplyr::union(df1, df2)
  )
  expect_equal(
    intersect(pl1, pl2) |> as_tibble(),
    dplyr::intersect(df1, df2)
  )
  expect_equal(
    setdiff(pl1, pl2) |> as_tibble(),
    dplyr::setdiff(df1, df2)
  )
  expect_equal(
    symdiff(pl1, pl2) |> as_tibble(),
    dplyr::symdiff(df1, df2)
  )
  expect_equal(
    intersect(lf1, lf2) |> collect() |> as_tibble(),
    dplyr::intersect(df1, df2)
  )

  expect_true(setequal(pl1, pl1))
  expect_false(setequal(pl1, pl2))
  expect_error(setequal(lf1, lf2))
})
