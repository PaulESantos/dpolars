check_polars_data <- function(x, env = caller_env()) {
  if (!is_polars_df(x) && !is_polars_lf(x)) {
    cli_abort(
      "The data must be a Polars DataFrame or LazyFrame.",
      call = env
    )
  }
}

#' Convert or test `dpolars` frames
#'
#' `as_dpolars_df()` and `as_dpolars_lf()` wrap a Polars `DataFrame` /
#' `LazyFrame` (or an R `data.frame` / `tibble`) in the dedicated `dpolars_df` /
#' `dpolars_lf` classes so that `dpolars` never conflicts with `dplyr`,
#' `polars`, or `tidypolars` S3 methods.
#'
#' @param x A `data.frame`, `tibble`, `polars_data_frame`, or
#'   `polars_lazy_frame`.
#' @param ... Passed to [as_dpolars_df()] or [as_dpolars_lf()].
#'
#' @return A `dpolars_df` or `dpolars_lf` object (for `as_*`), or a logical
#'   scalar (for `is_*`).
#' @export
as_dpolars_df <- function(x, ...) {
  if (!is_polars_df(x)) {
    x <- polars::as_polars_df(x, ...)
  }
  add_dpolars_class(x)
}

#' @rdname as_dpolars_df
#' @export
as_dpolars_lf <- function(x, ...) {
  if (!is_polars_lf(x)) {
    x <- polars::as_polars_lf(x, ...)
  }
  add_dpolars_class(x)
}

#' @rdname as_dpolars_df
#' @export
is_dpolars_df <- function(x) {
  inherits(x, "dpolars_df")
}

#' @rdname as_dpolars_df
#' @export
is_dpolars_lf <- function(x) {
  inherits(x, "dpolars_lf")
}

add_dpolars_class <- function(x) {
  extra <- character(0)
  if (is_polars_df(x) && !inherits(x, "dpolars_df")) {
    extra <- c("dpolars_df", "dpolars")
  } else if (is_polars_lf(x) && !inherits(x, "dpolars_lf")) {
    extra <- c("dpolars_lf", "dpolars")
  } else if (!inherits(x, "dpolars")) {
    extra <- "dpolars"
  }
  if (length(extra) > 0L) {
    class(x) <- unique(c(extra, class(x)))
  }
  x
}

# Run a Polars operation, replacing its nested error chain by the root message
# so that users see the actionable error and not the "Evaluation failed in
# `$...()`" wrappers.
with_polars_errors <- function(expr, call = caller_env()) {
  tryCatch(
    expr,
    error = function(e) {
      # Get the innermost error message, the one reported by rust-polars and not
      # all the r-polars wrappers.
      while (!is.null(e$parent)) {
        e <- e$parent
      }
      error <- paste(c(conditionMessage(e), e$body), collapse = "\n")
      # Polars adds a message "This error occurred in the following expression...",
      # which is helpful for Python users but just confusing for dpolars users.
      error <- gsub("\\s+This error occurred in.*", "", error)
      # cli collapses newlines into spaces, so we use cli's hard line breaks instead (\f)
      error <- gsub("\n+", "\f", error)
      cli_abort("{error}", call = call)
    }
  )
}
