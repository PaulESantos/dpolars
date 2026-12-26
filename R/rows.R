#' Manipulate individual rows of Polars Data/LazyFrames
#'
#' These S3 methods implement `dplyr`'s `rows_*()` verbs for Polars
#' `DataFrame` and `LazyFrame` objects without masking `dplyr` functions:
#' * `rows_append()` appends all rows from `y` to `x`.
#' * `rows_insert()` adds new rows from `y` whose keys are not in `x`.
#' * `rows_update()` modifies existing rows in `x` matching keys in `y`.
#' * `rows_patch()` fills `NA` values in `x` using matching rows from `y`.
#' * `rows_upsert()` updates matching rows in `x` and inserts new rows from `y`.
#' * `rows_delete()` deletes rows from `x` matching keys in `y`.
#'
#' For `LazyFrame` inputs, `conflict = "error"` and `unmatched = "error"`
#' cannot be validated without materializing data; pass `"ignore"` or call
#' [collect()] first.
#'
#' @param x,y Polars DataFrames or LazyFrames.
#' @param by Character vector of key column names. Defaults to the first column
#'   of `y` (matching `dplyr`).
#' @param ... Unused, must be empty.
#' @param conflict For `rows_insert()`, one of `"error"` (default) or
#'   `"ignore"`.
#' @param unmatched For `rows_update()`, `rows_patch()`, and `rows_delete()`,
#'   one of `"error"` (default) or `"ignore"`.
#' @param copy Not supported (both `x` and `y` must already be Polars frames).
#' @param in_place Not supported (`in_place = TRUE` errors).
#'
#' @name rows_polars
NULL

check_rows_inputs <- function(x, y, by = NULL, require_subset = TRUE, copy = FALSE, in_place = FALSE, env = caller_env()) {
  if (isTRUE(in_place)) {
    cli_abort("{.pkg dpolars} does not support {.code in_place = TRUE}.", call = env)
  }
  if (isTRUE(copy)) {
    cli_abort("{.pkg dpolars} does not support {.code copy = TRUE}.", call = env)
  }
  if (!((is_polars_df(x) && is_polars_df(y)) || (is_polars_lf(x) && is_polars_lf(y)))) {
    cli_abort(
      "Both {.arg x} and {.arg y} must be Polars DataFrames or both must be LazyFrames.",
      call = env
    )
  }

  cols_x <- names(x)
  cols_y <- names(y)
  if (isTRUE(require_subset)) {
    extra <- setdiff(cols_y, cols_x)
    if (length(extra) > 0) {
      cli_abort(
        "All columns in {.arg y} must exist in {.arg x}. Missing: {.val {extra}}.",
        call = env
      )
    }
  }

  if (is.null(by)) {
    if (length(cols_y) == 0) {
      cli_abort("{.arg y} must have at least one column when {.arg by} is {.code NULL}.", call = env)
    }
    by <- cols_y[1]
  }
  if (!is.character(by) || length(by) == 0) {
    cli_abort("{.arg by} must be a non-empty character vector.", call = env)
  }
  missing_by_x <- setdiff(by, cols_x)
  missing_by_y <- setdiff(by, cols_y)
  if (length(missing_by_x) > 0 || length(missing_by_y) > 0) {
    cli_abort(
      c(
        "All {.arg by} columns must exist in both {.arg x} and {.arg y}.",
        if (length(missing_by_x) > 0) c(x = "Missing in {.arg x}: {.val {missing_by_x}}."),
        if (length(missing_by_y) > 0) c(x = "Missing in {.arg y}: {.val {missing_by_y}}.")
      ),
      call = env
    )
  }

  list(by = by, cols_x = cols_x, cols_y = cols_y)
}

check_rows_unique_keys <- function(y, by, env = caller_env()) {
  if (is_polars_df(y)) {
    dups <- y$select(!!!by)$is_duplicated()$any()
    if (isTRUE(dups)) {
      cli_abort(
        "{.arg y} key values must be unique for {.val {by}}.",
        call = env
      )
    }
  }
}

#' @rdname rows_polars
#' @export
rows_append.polars_data_frame <- function(x, y, ..., copy = FALSE, in_place = FALSE) {
  x <- tag_frame(x, substitute(x))
  y <- tag_frame(y, substitute(y))
  rlang::check_dots_empty0(...)

  if (isTRUE(in_place)) {
    cli_abort("{.pkg dpolars} does not support {.code in_place = TRUE}.")
  }
  if (isTRUE(copy)) {
    cli_abort("{.pkg dpolars} does not support {.code copy = TRUE}.")
  }
  if (!((is_polars_df(x) && is_polars_df(y)) || (is_polars_lf(x) && is_polars_lf(y)))) {
    cli_abort(
      "Both {.arg x} and {.arg y} must be Polars DataFrames or both must be LazyFrames."
    )
  }
  extra <- setdiff(names(y), names(x))
  if (length(extra) > 0) {
    cli_abort(
      "All columns in {.arg y} must exist in {.arg x}. Missing: {.val {extra}}."
    )
  }

  out <- with_polars_errors(pl$concat(x, y, how = "diagonal_relaxed"))
  add_tidypolars_class(out)
}

#' @rdname rows_polars
#' @export
rows_append.polars_lazy_frame <- rows_append.polars_data_frame

#' @rdname rows_polars
#' @export
rows_insert.polars_data_frame <- function(
  x,
  y,
  by = NULL,
  ...,
  conflict = c("error", "ignore"),
  copy = FALSE,
  in_place = FALSE
) {
  x <- tag_frame(x, substitute(x))
  y <- tag_frame(y, substitute(y))
  rlang::check_dots_empty0(...)
  conflict <- rlang::arg_match0(conflict, values = c("error", "ignore"))
  info <- check_rows_inputs(x, y, by = by, require_subset = TRUE, copy = copy, in_place = in_place)

  if (is_polars_lf(x) && conflict == "error") {
    cli_abort(
      c(
        "{.fn rows_insert} with {.code conflict = \"error\"} is not supported on a LazyFrame.",
        "i" = "Use {.code conflict = \"ignore\"} or call {.fn collect} on both inputs first."
      )
    )
  }

  if (conflict == "error") {
    existing <- x$join(y, on = info$by, how = "semi", nulls_equal = TRUE)
    if (nrow(existing) > 0L) {
      cli_abort(
        "Attempting to insert duplicate rows on key {.val {info$by}}."
      )
    }
    to_add <- y
  } else {
    to_add <- y$join(x, on = info$by, how = "anti", nulls_equal = TRUE)
  }

  out <- with_polars_errors(pl$concat(x, to_add, how = "diagonal_relaxed"))
  add_tidypolars_class(out)
}

#' @rdname rows_polars
#' @export
rows_insert.polars_lazy_frame <- rows_insert.polars_data_frame

#' @rdname rows_polars
#' @export
rows_delete.polars_data_frame <- function(
  x,
  y,
  by = NULL,
  ...,
  unmatched = c("error", "ignore"),
  copy = FALSE,
  in_place = FALSE
) {
  x <- tag_frame(x, substitute(x))
  y <- tag_frame(y, substitute(y))
  rlang::check_dots_empty0(...)
  unmatched <- rlang::arg_match0(unmatched, values = c("error", "ignore"))
  info <- check_rows_inputs(x, y, by = by, require_subset = TRUE, copy = copy, in_place = in_place)

  if (is_polars_lf(x) && unmatched == "error") {
    cli_abort(
      c(
        "{.fn rows_delete} with {.code unmatched = \"error\"} is not supported on a LazyFrame.",
        "i" = "Use {.code unmatched = \"ignore\"} or call {.fn collect} on both inputs first."
      )
    )
  }

  if (unmatched == "error") {
    missing_rows <- y$join(x, on = info$by, how = "anti", nulls_equal = TRUE)
    if (nrow(missing_rows) > 0L) {
      cli_abort(
        "Attempting to delete missing rows on key {.val {info$by}}."
      )
    }
  }

  out <- with_polars_errors(
    x$join(y$select(!!!info$by), on = info$by, how = "anti", nulls_equal = TRUE)
  )
  add_tidypolars_class(out)
}

#' @rdname rows_polars
#' @export
rows_delete.polars_lazy_frame <- rows_delete.polars_data_frame

rows_update_patch_impl <- function(
  x,
  y,
  by = NULL,
  ...,
  unmatched = c("error", "ignore"),
  copy = FALSE,
  in_place = FALSE,
  patch = FALSE
) {
  rlang::check_dots_empty0(...)
  unmatched <- rlang::arg_match0(unmatched, values = c("error", "ignore"))
  info <- check_rows_inputs(x, y, by = by, require_subset = TRUE, copy = copy, in_place = in_place)
  fn_name <- if (isTRUE(patch)) "rows_patch" else "rows_update"

  if (is_polars_lf(x) && unmatched == "error") {
    cli_abort(
      c(
        "{.fn {fn_name}} with {.code unmatched = \"error\"} is not supported on a LazyFrame.",
        "i" = "Use {.code unmatched = \"ignore\"} or call {.fn collect} on both inputs first."
      )
    )
  }

  if (is_polars_df(x)) {
    check_rows_unique_keys(y, info$by)
    if (unmatched == "error") {
      missing_rows <- y$join(x, on = info$by, how = "anti", nulls_equal = TRUE)
      if (nrow(missing_rows) > 0L) {
        cli_abort(
          "Attempting to modify missing rows on key {.val {info$by}}."
        )
      }
    }
  }

  update_cols <- setdiff(info$cols_y, info$by)
  if (length(update_cols) == 0L) {
    return(add_tidypolars_class(x))
  }

  suffix <- "__dpolars_rhs__"
  match_flag <- "__dpolars_matched__"
  y_tagged <- y$with_columns(pl$lit(TRUE)$alias(match_flag))

  joined <- with_polars_errors(
    x$join(
      y_tagged,
      on = info$by,
      how = "left",
      suffix = suffix,
      nulls_equal = TRUE,
      maintain_order = "left"
    )
  )

  matched <- pl$col(match_flag)$fill_null(FALSE)
  exprs <- lapply(update_cols, function(col) {
    rhs_col <- paste0(col, suffix)
    if (isTRUE(patch)) {
      pl$when(matched & pl$col(col)$is_null())$then(pl$col(rhs_col))$otherwise(
        pl$col(col)
      )$alias(col)
    } else {
      pl$when(matched)$then(pl$col(rhs_col))$otherwise(pl$col(col))$alias(col)
    }
  })

  out <- with_polars_errors(
    joined$with_columns(!!!exprs)$select(!!!info$cols_x)
  )
  add_tidypolars_class(out)
}

#' @rdname rows_polars
#' @export
rows_update.polars_data_frame <- function(
  x,
  y,
  by = NULL,
  ...,
  unmatched = c("error", "ignore"),
  copy = FALSE,
  in_place = FALSE
) {
  x <- tag_frame(x, substitute(x))
  y <- tag_frame(y, substitute(y))
  rows_update_patch_impl(
    x, y, by = by, ..., unmatched = unmatched,
    copy = copy, in_place = in_place, patch = FALSE
  )
}

#' @rdname rows_polars
#' @export
rows_update.polars_lazy_frame <- rows_update.polars_data_frame

#' @rdname rows_polars
#' @export
rows_patch.polars_data_frame <- function(
  x,
  y,
  by = NULL,
  ...,
  unmatched = c("error", "ignore"),
  copy = FALSE,
  in_place = FALSE
) {
  x <- tag_frame(x, substitute(x))
  y <- tag_frame(y, substitute(y))
  rows_update_patch_impl(
    x, y, by = by, ..., unmatched = unmatched,
    copy = copy, in_place = in_place, patch = TRUE
  )
}

#' @rdname rows_polars
#' @export
rows_patch.polars_lazy_frame <- rows_patch.polars_data_frame

#' @rdname rows_polars
#' @export
rows_upsert.polars_data_frame <- function(
  x,
  y,
  by = NULL,
  ...,
  copy = FALSE,
  in_place = FALSE
) {
  x <- tag_frame(x, substitute(x))
  y <- tag_frame(y, substitute(y))
  rlang::check_dots_empty0(...)
  info <- check_rows_inputs(x, y, by = by, require_subset = TRUE, copy = copy, in_place = in_place)

  if (is_polars_df(x)) {
    check_rows_unique_keys(y, info$by)
  }

  updated <- rows_update_patch_impl(
    x, y, by = info$by, unmatched = "ignore",
    copy = copy, in_place = in_place, patch = FALSE
  )
  to_insert <- y$join(x, on = info$by, how = "anti", nulls_equal = TRUE)
  out <- with_polars_errors(pl$concat(updated, to_insert, how = "diagonal_relaxed"))
  add_tidypolars_class(out)
}

#' @rdname rows_polars
#' @export
rows_upsert.polars_lazy_frame <- rows_upsert.polars_data_frame
