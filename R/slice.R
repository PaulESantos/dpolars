#' Subset rows of a Data/LazyFrame
#'
#' @param .data A Polars Data/LazyFrame
#' @param n The number of rows to select from the start or the end of the data.
#' Cannot be used with `prop`.
#' @param by Optionally, a selection of columns to group by for just this
#'   operation, functioning as an alternative to `group_by()`. The group order
#'   is not maintained, use `group_by()` if you want more control over it.
#' @inheritParams rlang::check_dots_empty0
#'
#' @inheritSection left_join.polars_data_frame Unknown arguments
#'
#' @export
#' @examplesIf require("dplyr", quietly = TRUE)
#' pl_test <- polars::as_polars_df(iris)
#' slice_head(pl_test, n = 3)
#' slice_tail(pl_test, n = 3)
#' slice_sample(pl_test, n = 5)
#' slice_sample(pl_test, prop = 0.1)
slice_tail.polars_data_frame <- function(.data, ..., n, by = NULL) {
  .data <- tag_frame(.data, substitute(.data))
  grps <- get_grps(.data, rlang::enquo(by), env = rlang::current_env())
  mo <- attributes(.data)$maintain_grp_order %||% FALSE
  is_grouped <- !is.null(grps)

  if (is_grouped) {
    col_order <- names(.data)
    non_grps <- setdiff(names(.data), grps)
    out <- .data$group_by(grps, .maintain_order = mo)$agg(
      pl$all()$tail(n)
    )$explode(non_grps, empty_as_null = FALSE)$select(!!!col_order)
  } else {
    out <- .data$tail(n)
  }

  out <- if (is_grouped && missing(by)) {
    group_by(out, all_of(grps), maintain_order = mo)
  } else {
    out
  }

  add_tidypolars_class(out)
}

#' @rdname slice_tail.polars_data_frame
#' @export
slice_tail.polars_lazy_frame <- slice_tail.polars_data_frame

#' @rdname slice_tail.polars_data_frame
#' @export
slice_head.polars_data_frame <- function(.data, ..., n, by = NULL) {
  .data <- tag_frame(.data, substitute(.data))
  grps <- get_grps(.data, rlang::enquo(by), env = rlang::current_env())
  mo <- attributes(.data)$maintain_grp_order %||% FALSE
  is_grouped <- !is.null(grps)

  if (is_grouped) {
    col_order <- names(.data)
    non_grps <- setdiff(names(.data), grps)
    out <- .data$group_by(grps, .maintain_order = mo)$agg(
      pl$all()$head(n)
    )$explode(non_grps, empty_as_null = FALSE)$select(!!!col_order)
  } else {
    out <- .data$head(n)
  }

  out <- if (is_grouped && missing(by)) {
    group_by(out, all_of(grps), maintain_order = mo)
  } else {
    out
  }

  add_tidypolars_class(out)
}

#' @rdname slice_tail.polars_data_frame
#' @export
slice_head.polars_lazy_frame <- slice_head.polars_data_frame

#' @param prop Proportion of rows to select. Cannot be used with `n`.
#' @param replace Perform the sampling with replacement (`TRUE`) or without
#' (`FALSE`).
#'
#' @rdname slice_tail.polars_data_frame
#' @export
slice_sample.polars_data_frame <- function(
  .data,
  ...,
  n = NULL,
  prop = NULL,
  by = NULL,
  replace = FALSE
) {
  .data <- tag_frame(.data, substitute(.data))
  check_dots_empty_ignore(..., .unsupported = "weight_by")

  grps <- get_grps(.data, rlang::enquo(by), env = rlang::current_env())
  mo <- attributes(.data)$maintain_grp_order %||% FALSE
  is_grouped <- !is.null(grps)

  if (!is.null(n) && !is.null(prop)) {
    cli_abort("You must provide either {.code n} or {.code prop}, not both.")
  }
  if (is.null(n) && is.null(prop)) {
    n <- 1
  }
  if (isFALSE(replace)) {
    if (!is_grouped && !is.null(n) && n > nrow(.data)) {
      n <- nrow(.data)
    }
    if (!is.null(prop) && prop > 1) {
      prop <- 1
    }
  }

  if (is_grouped) {
    temp_row <- "__tidypolars_slice_sample_row__"
    row_expr <- pl$struct(names(.data))

    sample_expr <- if (isFALSE(replace) && !is.null(n) && isTRUE(n >= 0)) {
      row_expr$shuffle()$head(n)
    } else {
      row_expr$sample(
        n = n,
        fraction = prop,
        with_replacement = replace,
        shuffle = TRUE
      )
    }

    out <- .data$group_by(grps, .maintain_order = mo)$agg(
      sample_expr$alias(temp_row)
    )$explode(temp_row, empty_as_null = FALSE)$select(temp_row)$unnest(temp_row)
  } else {
    out <- .data$sample(
      n = n,
      fraction = prop,
      with_replacement = replace,
      shuffle = TRUE
    )
  }

  out <- if (is_grouped && missing(by)) {
    group_by(out, all_of(grps), maintain_order = mo)
  } else {
    out
  }

  add_tidypolars_class(out)
}

#' Subset rows using their positions
#'
#' `slice()` lets you index rows by their (integer) locations. It allows you to
#' select, remove, and duplicate rows.
#'
#' @param .data A Polars Data/LazyFrame.
#' @param ... Integer row indices (1-based). Positive values select rows;
#'   negative values drop rows. Mixing positive and negative values is an error.
#' @param .by Optionally, a selection of columns to group by for just this
#'   operation.
#' @param .preserve Not supported by `dpolars`.
#'
#' @export
slice.polars_data_frame <- function(.data, ..., .by = NULL, .preserve = FALSE) {
  .data <- tag_frame(.data, substitute(.data))
  if (!missing(.preserve) && isTRUE(.preserve)) {
    cli_abort(
      "{.pkg dpolars} doesn't support {.code .preserve = TRUE} in {.fn slice}."
    )
  }

  grps <- get_grps(.data, rlang::enquo(.by), env = rlang::current_env())
  mo <- attributes(.data)$maintain_grp_order %||% FALSE
  is_grouped <- !is.null(grps)

  dots <- rlang::enquos(...)
  if (length(dots) == 0) {
    return(add_tidypolars_class(.data))
  }

  idx_vals <- unlist(
    lapply(dots, function(q) rlang::eval_tidy(q, env = rlang::quo_get_env(q))),
    use.names = FALSE
  )
  idx_vals <- idx_vals[!is.na(idx_vals)]

  if (length(idx_vals) == 0) {
    out <- .data$head(0)
    out <- if (is_grouped && missing(.by)) {
      group_by(out, all_of(grps), maintain_order = mo)
    } else {
      out
    }
    return(add_tidypolars_class(out))
  }

  if (!is.numeric(idx_vals) || any(idx_vals != trunc(idx_vals))) {
    cli_abort("{.code ...} must contain integer row indices in {.fn slice}.")
  }
  idx_vals <- as.integer(idx_vals)
  idx_vals <- idx_vals[idx_vals != 0L]

  if (length(idx_vals) == 0) {
    out <- .data$head(0)
  } else {
    has_pos <- any(idx_vals > 0L)
    has_neg <- any(idx_vals < 0L)
    if (has_pos && has_neg) {
      cli_abort("Cannot mix positive and negative indices in {.fn slice}.")
    }

    row_nr <- pl$int_range(1L, pl$len() + 1L)
    if (has_pos) {
      if (is_grouped) {
        temp_row <- "__dpolars_slice_row__"
        row_expr <- pl$struct(names(.data))
        idx_lit <- pl$lit(idx_vals - 1L)$filter(
          pl$lit(idx_vals - 1L) < pl$len()
        )
        out <- .data$group_by(grps, .maintain_order = mo)$agg(
          row_expr$gather(idx_lit)$alias(temp_row)
        )$explode(temp_row, empty_as_null = FALSE)$select(temp_row)$unnest(
          temp_row
        )
      } else {
        if (is_polars_df(.data)) {
          valid_idx <- idx_vals[idx_vals <= nrow(.data)] - 1L
          out <- if (length(valid_idx) == 0) {
            .data$head(0)
          } else {
            temp_idx <- pl$DataFrame(`__dpolars_row_idx__` = valid_idx)$with_columns(
              pl$col("__dpolars_row_idx__")$cast(pl$UInt32)
            )
            temp_idx$join(
              .data$with_row_index(name = "__dpolars_row_idx__", offset = 0L),
              on = "__dpolars_row_idx__",
              how = "left",
              maintain_order = "left"
            )$drop("__dpolars_row_idx__")
          }
        } else {
          temp_idx <- pl$LazyFrame(`__dpolars_row_idx__` = idx_vals - 1L)$with_columns(
            pl$col("__dpolars_row_idx__")$cast(pl$UInt32)
          )
          out <- temp_idx$join(
            .data$with_row_index(name = "__dpolars_row_idx__", offset = 0L),
            on = "__dpolars_row_idx__",
            how = "inner",
            maintain_order = "left"
          )$drop("__dpolars_row_idx__")
        }
      }
    } else {
      drop_pos <- abs(idx_vals)
      cond <- row_nr$is_in(pl$lit(drop_pos)$implode())$not()
      if (is_grouped) {
        cond <- cond$over(!!!grps)
      }
      out <- .data$filter(cond)
    }
  }

  out <- if (is_grouped && missing(.by)) {
    group_by(out, all_of(grps), maintain_order = mo)
  } else {
    out
  }

  add_tidypolars_class(out)
}

#' @rdname slice.polars_data_frame
#' @export
slice.polars_lazy_frame <- slice.polars_data_frame

#' Select rows with the lowest or highest values of a variable
#'
#' @param .data A Polars Data/LazyFrame.
#' @param order_by Variable or function of variables to order by.
#' @param ... Unused, must be empty.
#' @param n,prop Provide either `n`, the number of rows, or `prop`, the
#'   proportion of rows to select. If neither are supplied, `n = 1` will be
#'   used.
#' @param by Optionally, a selection of columns to group by for just this
#'   operation.
#' @param with_ties Should ties be kept together? Defaults to `TRUE`.
#' @param na_rm Should missing values in `order_by` be removed? Defaults to
#'   `TRUE`.
#'
#' @export
slice_min.polars_data_frame <- function(
  .data,
  order_by,
  ...,
  n,
  prop,
  by = NULL,
  with_ties = TRUE,
  na_rm = TRUE
) {
  slice_minmax_impl(
    .data = .data,
    order_by = rlang::enquo(order_by),
    ...,
    n = if (missing(n)) NULL else n,
    prop = if (missing(prop)) NULL else prop,
    by = rlang::enquo(by),
    with_ties = with_ties,
    na_rm = na_rm,
    descending = FALSE
  )
}

#' @rdname slice_min.polars_data_frame
#' @export
slice_min.polars_lazy_frame <- slice_min.polars_data_frame

#' @rdname slice_min.polars_data_frame
#' @export
slice_max.polars_data_frame <- function(
  .data,
  order_by,
  ...,
  n,
  prop,
  by = NULL,
  with_ties = TRUE,
  na_rm = TRUE
) {
  slice_minmax_impl(
    .data = .data,
    order_by = rlang::enquo(order_by),
    ...,
    n = if (missing(n)) NULL else n,
    prop = if (missing(prop)) NULL else prop,
    by = rlang::enquo(by),
    with_ties = with_ties,
    na_rm = na_rm,
    descending = TRUE
  )
}

#' @rdname slice_min.polars_data_frame
#' @export
slice_max.polars_lazy_frame <- slice_max.polars_data_frame

slice_minmax_impl <- function(
  .data,
  order_by,
  ...,
  n = NULL,
  prop = NULL,
  by = NULL,
  with_ties = TRUE,
  na_rm = TRUE,
  descending = FALSE
) {
  .data <- tag_frame(.data, substitute(.data))
  rlang::check_dots_empty0(...)

  if (rlang::quo_is_missing(order_by)) {
    cli_abort("Argument {.arg order_by} is absent, but must be supplied.")
  }
  if (!is.null(n) && !is.null(prop)) {
    cli_abort("You must provide either {.code n} or {.code prop}, not both.")
  }
  if (is.null(n) && is.null(prop)) {
    n <- 1L
  }

  check_bool(with_ties)
  check_bool(na_rm)

  grps <- get_grps(.data, by, env = rlang::caller_env())
  mo <- attributes(.data)$maintain_grp_order %||% FALSE
  is_grouped <- !is.null(grps)

  order_expr <- translate_expr(
    .data = .data,
    order_by,
    env = rlang::caller_env(),
    caller = rlang::quo_get_env(order_by)
  )

  temp_key <- "__dpolars_slice_key__"
  while (temp_key %in% names(.data)) {
    temp_key <- paste0("_", temp_key)
  }

  work <- with_polars_errors(.data$with_columns(order_expr$alias(temp_key)))
  key_col <- pl$col(temp_key)

  if (isTRUE(na_rm)) {
    work <- work$filter(is_null_or_nan(key_col)$not())
  }

  sort_key <- pl$when(is_null_or_nan(key_col))$then(pl$lit(NULL))$otherwise(
    key_col
  )
  rank_key <- if (isTRUE(descending)) {
    -(sort_key$rank(method = "dense")$cast(pl$Int64))
  } else {
    sort_key
  }

  rank_method <- if (isTRUE(with_ties)) "min" else "ordinal"
  rank_expr <- rank_key$rank(method = rank_method)

  k_expr <- if (!is.null(n)) {
    check_number_whole(n, min = 0, allow_na = FALSE)
    pl$lit(as.integer(n))
  } else {
    check_number_decimal(prop, min = 0, max = 1, allow_na = FALSE)
    (pl$len() * prop)$floor()
  }

  cond <- rank_expr <= k_expr
  if (is_grouped) {
    cond <- cond$over(!!!grps)
  }

  out <- work$filter(cond)
  if (is_grouped) {
    out <- out$sort(
      !!!grps,
      sort_key,
      descending = c(rep(FALSE, length(grps)), descending),
      nulls_last = TRUE,
      maintain_order = TRUE
    )
  } else {
    out <- out$sort(
      sort_key,
      descending = descending,
      nulls_last = TRUE,
      maintain_order = TRUE
    )
  }

  out <- out$drop(temp_key)

  out <- if (is_grouped && rlang::quo_is_null(by)) {
    group_by(out, all_of(grps), maintain_order = mo)
  } else {
    out
  }

  add_tidypolars_class(out)
}
