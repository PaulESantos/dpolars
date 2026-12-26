#' Remove or keep only duplicated rows in a Data/LazyFrame
#'
#' By default, duplicates are looked for in all variables. It is possible to
#' specify a subset of variables where duplicates should be looked for. It is
#' also possible to keep either the first occurrence, the last occurrence or
#' remove all duplicates.
#'
#' @param .data A Polars Data/LazyFrame
#' @param ... <[`data-masking`][rlang::args_data_masking]> Variables to use when
#'   determining uniqueness. If omitted, all variables are used.
#' @param .keep_all If TRUE, keep all variables in .data after duplicated rows are removed.
#' @param keep Either "first" (keep the first occurrence of the duplicated row),
#'  "last" (last occurrence) or "none" (remove all ofccurences of duplicated
#'  rows).
#' @param maintain_order Maintain row order. This is the default but it can
#'  slow down the process with large datasets and it prevents the use of
#'  streaming.
#'
#' @export
#' @examplesIf require("dplyr", quietly = TRUE)
#' pl_test <- polars::pl$DataFrame(
#'   iso_o = c(rep(c("AA", "AB"), each = 2), "AC", "DC"),
#'   iso_d = rep(c("BA", "BB", "BC"), each = 2),
#'   value = c(2, 2, 3, 4, 5, 6)
#' ) |>
#'   as_dpolars_df()
#'
#' distinct(pl_test)
#' distinct(pl_test, iso_o)
#'
#' duplicated_rows_dpolars(pl_test)
#' duplicated_rows_dpolars(pl_test, iso_o, iso_d)

distinct.dpolars_df <- function(
  .data,
  ...,
  .keep_all = FALSE,
  keep = "first",
  maintain_order = TRUE
) {
  .data <- tag_frame(.data, substitute(.data))
  grps <- attributes(.data)$pl_grps
  mo <- attributes(.data)$maintain_grp_order %||% FALSE

  vars <- tidyselect_dots(.data, ...)
  if (length(vars) == 0) {
    vars <- names(.data)
  } else {
    vars <- unique(c(grps, vars))
  }
  if (!.keep_all) {
    .data <- .data$select(!!!vars)
  }
  out <- .data$unique(
    !!!vars,
    keep = keep,
    maintain_order = maintain_order
  )
  if (length(grps) > 0) {
    out <- group_by(add_dpolars_class(out), all_of(grps), maintain_order = mo)
  }
  add_dpolars_class(out)
}

#' @rdname distinct.dpolars_df
#' @export
distinct.dpolars_lf <- distinct.dpolars_df

#' @rdname distinct.dpolars_df
#' @export

duplicated_rows_dpolars <- function(.data, ...) {
  .data <- tag_frame(.data, substitute(.data))
  grps <- attributes(.data)$pl_grps
  mo <- attributes(.data)$maintain_grp_order %||% FALSE

  vars <- tidyselect_dots(.data, ...)
  if (length(vars) == 0) {
    vars <- names(.data)
  } else {
    vars <- unique(c(grps, vars))
  }
  out <- .data$filter(pl$struct(vars)$is_duplicated())
  if (length(grps) > 0) {
    out <- group_by(add_dpolars_class(out), all_of(grps), maintain_order = mo)
  }
  add_dpolars_class(out)
}
