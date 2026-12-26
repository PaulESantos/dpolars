#' Group by one or more variables
#'
#' Most data operations are done on groups defined by variables. `group_by()`
#' takes an existing Polars Data/LazyFrame and converts it into a grouped one
#' where operations are performed "by group". `ungroup()` removes grouping.
#'
#' @param .data A Polars Data/LazyFrame
#' @param ... Variables to group by (used in `group_by()` only). Not used in
#' `ungroup()`.
#' @param maintain_order Maintain row order. For performance reasons, this is
#' `FALSE` by default). Setting it to `TRUE` can slow down the process with
#' large datasets and prevents the use of streaming.
#' @param .add When `FALSE` (default), `group_by()` will override existing
#' groups. To add to the existing groups, use `.add = TRUE`.
#' @param .drop Unsupported. It is only present to provide a good error message
#' if specified by the user.
#'
#' @export
#' @examplesIf require("dplyr", quietly = TRUE)
#' by_cyl <- mtcars |>
#'   as_dpolars_df() |>
#'   group_by(cyl)
#'
#' by_cyl
#'
#' by_cyl |> summarise(
#'   disp = mean(disp),
#'   hp = mean(hp)
#' )
#' by_cyl |> filter(disp == max(disp))
#'
group_by.dpolars_df <- function(
  .data,
  ...,
  maintain_order = FALSE,
  .add = FALSE,
  .drop = TRUE
) {
  .data <- tag_frame(.data, substitute(.data))
  if (isFALSE(.drop)) {
    cli_abort(
      "{.pkg dpolars} doesn't support {.code .drop = FALSE} in {.fn group_by}."
    )
  }

  if (isTRUE(attributes(.data)$grp_type == "rowwise")) {
    cli_abort(
      c(
        "Cannot use {.fn group_by} if {.fn rowwise} is also used.",
        "i" = "Use {.fn ungroup} first, and then {.fn group_by}."
      )
    )
  }

  disallow_named_expressions(...)
  vars <- tidyselect_dots(.data, ...)

  if (isTRUE(.add)) {
    existing_groups <- attributes(.data)$pl_grps
    vars <- unique(c(existing_groups, vars))
  }

  if (length(vars) == 0) {
    return(ungroup(add_dpolars_class(.data)))
  }
  # need to clone, otherwise the data gets attributes, even if unassigned
  .data2 <- .data$clone()
  attr(.data2, "pl_grps") <- vars
  attr(.data2, "maintain_grp_order") <- maintain_order
  add_dpolars_class(.data2)
}

#' @param x A Polars Data/LazyFrame
#' @rdname group_by.dpolars_df
#' @export

ungroup.dpolars_df <- function(x, ...) {
  x <- tag_frame(x, substitute(x))
  # need to clone, otherwise the original data loses its attributes, even if unassigned
  x2 <- x$clone()
  attributes(x2)$pl_grps <- NULL
  attributes(x2)$maintain_grp_order <- NULL
  attributes(x2)$grp_type <- NULL
  x2
}

#' @rdname group_by.dpolars_df
#' @export
group_by.dpolars_lf <- group_by.dpolars_df

#' @rdname group_by.dpolars_df
#' @export
ungroup.dpolars_lf <- ungroup.dpolars_df

#' Grouping metadata
#'
#' `group_vars()` returns a character vector with the names of the grouping
#' variables. `group_keys()` returns a data frame with one row per group.
#'
#' @param x,.tbl A Polars Data/LazyFrame
#'
#' @export
#' @examplesIf require("dplyr", quietly = TRUE)
#' pl_g <- as_dpolars_df(mtcars) |>
#'   group_by(cyl, am)
#'
#' group_vars(pl_g)
#'
#' group_keys(pl_g)
group_vars.dpolars_df <- function(x) {
  grps <- attributes(x)$pl_grps
  if (length(grps) > 0) {
    grps
  } else {
    character(0)
  }
}

#' @rdname group_vars.dpolars_df
#' @export
group_vars.dpolars_lf <- group_vars.dpolars_df

#' @export
tbl_vars.dpolars_df <- function(x) {
  names(x)
}

#' @export
tbl_vars.dpolars_lf <- tbl_vars.dpolars_df

#' @rdname group_vars.dpolars_df
#' @inheritParams rlang::args_dots_empty
#' @export
group_keys.dpolars_df <- function(.tbl, ...) {
  grps <- attributes(.tbl)$pl_grps
  if (length(grps) > 0) {
    out <- .tbl$group_by(grps)$agg(pl$lit(1))$drop("literal")$sort(grps)

    as_tibble(out)
  } else {
    tibble()
  }
}

#' @rdname group_vars.dpolars_df
#' @export
group_keys.dpolars_lf <- group_keys.dpolars_df

#' Grouping metadata
#'
#' `group_vars()` returns a character vector with the names of the grouping
#' variables. `group_keys()` returns a data frame with one row per group.
#'
#' @param .tbl A Polars Data/LazyFrame
#' @param ... If `.tbl` is not grouped, variables to group by. If `.tbl` is
#' already grouped, this is ignored.
#' @param .keep Should the grouping columns be kept?
#'
#' @export
#' @examplesIf require("dplyr", quietly = TRUE)
#' pl_g <- as_dpolars_df(iris) |>
#'   group_by(Species)
#'
#' group_split(pl_g)
group_split.dpolars_df <- function(.tbl, ..., .keep = TRUE) {
  grps <- attributes(.tbl)$pl_grps
  dots <- tidyselect_dots(.tbl, ...)

  if (length(grps) > 0 && length(dots) > 0) {
    cli_warn(
      "{.code .tbl} is already grouped so variables in {.code ...} are ignored."
    )
  }

  grps <- grps %||% dots

  .tbl$partition_by(grps, include_key = .keep)
}
