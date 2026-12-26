#' Transform each group to an arbitrary number of rows
#'
#' `reframe()` creates a new Data/LazyFrame by applying functions to columns of
#' an existing Data/LazyFrame. Unlike [summarize()], `reframe()` allows each
#' group to return any number of rows and always returns an ungrouped result.
#'
#' @param .data A Polars Data/LazyFrame.
#' @param ... <[`data-masking`][rlang::args_data_masking]> Name-value pairs of
#'   summary functions.
#' @param .by Optionally, a selection of columns to group by for just this
#'   operation.
#'
#' @export
reframe.polars_data_frame <- function(.data, ..., .by = NULL) {
  .data <- tag_frame(.data, substitute(.data))
  grps <- get_grps(.data, rlang::enquo(.by), env = rlang::current_env())
  mo <- attributes(.data)$maintain_grp_order %||% FALSE
  is_grouped <- !is.null(grps)

  .data_for_translation <- if (is_grouped) {
    select(.data, -all_of(grps))
  } else {
    .data
  }

  polars_exprs <- translate_dots(
    .data = .data_for_translation,
    ...,
    env = rlang::current_env(),
    caller = rlang::caller_env(),
    auto_name = TRUE
  )

  polars_exprs <- lapply(polars_exprs, \(x) {
    Filter(Negate(is.null), x)
  })
  polars_exprs <- Filter(\(x) length(x) > 0, polars_exprs)

  if (length(polars_exprs) == 0) {
    if (!is_grouped) {
      out <- if (is_polars_df(.data)) pl$DataFrame() else pl$LazyFrame()
    } else {
      out <- .data$group_by(grps, .maintain_order = mo)$agg()
    }
    return(add_tidypolars_class(out))
  }

  out <- .data
  for (i in seq_along(polars_exprs)) {
    sub <- polars_exprs[[i]]
    to_drop <- names(empty_elems(sub))
    sub <- compact(sub)

    if (length(sub) > 0) {
      if (is_grouped) {
        out <- with_polars_errors(
          out$group_by(grps, .maintain_order = mo)$agg(!!!sub)
        )
        non_grps <- setdiff(names(sub), grps)
        if (length(non_grps) > 0) {
          out <- with_polars_errors(
            out$explode(non_grps, empty_as_null = FALSE)
          )
        }
      } else {
        out <- with_polars_errors(out$select(!!!sub))
      }
    }

    if (length(to_drop) > 0) {
      out <- out$drop(to_drop)
    }
  }

  # reframe() always returns an ungrouped frame
  out <- ungroup(out)
  add_tidypolars_class(out)
}

#' @rdname reframe.polars_data_frame
#' @export
reframe.polars_lazy_frame <- reframe.polars_data_frame
