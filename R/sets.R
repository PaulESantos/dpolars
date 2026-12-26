#' Set operations for Polars Data/LazyFrames
#'
#' These functions override the set operations to work on Polars DataFrames and
#' LazyFrames:
#' * `union_all(x, y)` returns all rows from `x` and `y`, keeping duplicates.
#' * `union(x, y)` returns all unique rows from `x` and `y`.
#' * `intersect(x, y)` returns unique rows that appear in both `x` and `y`.
#' * `setdiff(x, y)` returns unique rows in `x` that do not appear in `y`.
#' * `symdiff(x, y)` returns unique rows that appear in `x` or `y`, but not both.
#' * `setequal(x, y)` checks whether `x` and `y` contain the same rows.
#'
#' @param x,y Polars DataFrames or LazyFrames with compatible columns.
#' @param ... Unused, must be empty.
#'
#' @name setops_polars
NULL

check_setop_inputs <- function(x, y, env = caller_env()) {
  if (!((is_polars_df(x) && is_polars_df(y)) || (is_polars_lf(x) && is_polars_lf(y)))) {
    cli_abort(
      "Both {.arg x} and {.arg y} must be Polars DataFrames or both must be LazyFrames.",
      call = env
    )
  }
  cols_x <- names(x)
  cols_y <- names(y)
  if (!setequal(cols_x, cols_y)) {
    missing_in_y <- setdiff(cols_x, cols_y)
    missing_in_x <- setdiff(cols_y, cols_x)
    cli_abort(
      c(
        "{.arg x} and {.arg y} are not compatible.",
        if (length(missing_in_y) > 0) c(x = "Cols in {.arg x} but not {.arg y}: {.val {missing_in_y}}."),
        if (length(missing_in_x) > 0) c(x = "Cols in {.arg y} but not {.arg x}: {.val {missing_in_x}}.")
      ),
      call = env
    )
  }
  invisible(cols_x)
}

#' @rdname setops_polars
#' @export
union_all.polars_data_frame <- function(x, y, ...) {
  x <- tag_frame(x, substitute(x))
  y <- tag_frame(y, substitute(y))
  rlang::check_dots_empty0(...)
  cols <- check_setop_inputs(x, y)
  y <- y$select(!!!cols)
  out <- with_polars_errors(pl$concat(x, y, how = "vertical_relaxed"))
  add_tidypolars_class(out)
}

#' @rdname setops_polars
#' @export
union_all.polars_lazy_frame <- union_all.polars_data_frame

#' @rdname setops_polars
#' @export
union.polars_data_frame <- function(x, y, ...) {
  x <- tag_frame(x, substitute(x))
  y <- tag_frame(y, substitute(y))
  rlang::check_dots_empty0(...)
  cols <- check_setop_inputs(x, y)
  y <- y$select(!!!cols)
  out <- with_polars_errors(
    pl$concat(x, y, how = "vertical_relaxed")$unique(
      maintain_order = TRUE
    )
  )
  add_tidypolars_class(out)
}

#' @rdname setops_polars
#' @export
union.polars_lazy_frame <- union.polars_data_frame

#' @rdname setops_polars
#' @export
intersect.polars_data_frame <- function(x, y, ...) {
  x <- tag_frame(x, substitute(x))
  y <- tag_frame(y, substitute(y))
  rlang::check_dots_empty0(...)
  cols <- check_setop_inputs(x, y)
  y <- y$select(!!!cols)
  out <- with_polars_errors(
    x$join(y, on = cols, how = "semi", nulls_equal = TRUE)$unique(
      maintain_order = TRUE
    )
  )
  add_tidypolars_class(out)
}

#' @rdname setops_polars
#' @export
intersect.polars_lazy_frame <- intersect.polars_data_frame

#' @rdname setops_polars
#' @export
setdiff.polars_data_frame <- function(x, y, ...) {
  x <- tag_frame(x, substitute(x))
  y <- tag_frame(y, substitute(y))
  rlang::check_dots_empty0(...)
  cols <- check_setop_inputs(x, y)
  y <- y$select(!!!cols)
  out <- with_polars_errors(
    x$join(y, on = cols, how = "anti", nulls_equal = TRUE)$unique(
      maintain_order = TRUE
    )
  )
  add_tidypolars_class(out)
}

#' @rdname setops_polars
#' @export
setdiff.polars_lazy_frame <- setdiff.polars_data_frame

#' @rdname setops_polars
#' @export
symdiff.polars_data_frame <- function(x, y, ...) {
  x <- tag_frame(x, substitute(x))
  y <- tag_frame(y, substitute(y))
  rlang::check_dots_empty0(...)
  cols <- check_setop_inputs(x, y)
  y <- y$select(!!!cols)
  only_x <- x$join(y, on = cols, how = "anti", nulls_equal = TRUE)
  only_y <- y$join(x, on = cols, how = "anti", nulls_equal = TRUE)
  out <- with_polars_errors(
    pl$concat(only_x, only_y, how = "vertical_relaxed")$unique(
      maintain_order = TRUE
    )
  )
  add_tidypolars_class(out)
}

#' @rdname setops_polars
#' @export
symdiff.polars_lazy_frame <- symdiff.polars_data_frame

#' @param ignore_col_order Should the column order be ignored? Defaults to `TRUE`.
#' @param ignore_row_order Should the row order be ignored? Defaults to `TRUE`.
#' @rdname setops_polars
#' @export
setequal.polars_data_frame <- function(
  x,
  y,
  ignore_col_order = TRUE,
  ignore_row_order = TRUE,
  ...
) {
  rlang::check_dots_empty0(...)
  check_bool(ignore_col_order)
  check_bool(ignore_row_order)

  if (!is_polars_df(x) || !is_polars_df(y)) {
    cli_abort(
      "{.fn setequal} requires Polars DataFrames. Call {.fn collect} on LazyFrames first."
    )
  }
  cols_x <- names(x)
  cols_y <- names(y)
  if (!setequal(cols_x, cols_y)) {
    return(FALSE)
  }
  if (!ignore_col_order && !identical(cols_x, cols_y)) {
    return(FALSE)
  }
  y <- y$select(!!!cols_x)

  if (!ignore_row_order) {
    if (nrow(x) != nrow(y)) {
      return(FALSE)
    }
    return(isTRUE(x$equals(y, null_equal = TRUE)))
  }

  diff_xy <- x$join(y, on = cols_x, how = "anti", nulls_equal = TRUE)
  diff_yx <- y$join(x, on = cols_x, how = "anti", nulls_equal = TRUE)
  nrow(diff_xy) == 0L && nrow(diff_yx) == 0L
}

#' @rdname setops_polars
#' @export
setequal.polars_lazy_frame <- function(
  x,
  y,
  ignore_col_order = TRUE,
  ignore_row_order = TRUE,
  ...
) {
  cli_abort(
    c(
      "{.fn setequal} cannot be evaluated lazily on a Polars LazyFrame.",
      "i" = "Call {.fn collect} on both inputs before calling {.fn setequal}."
    )
  )
}
