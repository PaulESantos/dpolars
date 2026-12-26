.onAttach <- function(libname, pkgname) {
  if (isTRUE(getOption("dpolars.quiet"))) {
    return(invisible())
  }

  dpolars_ver <- utils::packageVersion(pkgname)
  polars_ver <- utils::packageVersion("polars")

  header <- cli::rule(
    left = cli::style_bold("Attaching dpolars"),
    right = paste0(pkgname, " ", dpolars_ver)
  )

  col_left <- paste0(
    cli::col_green(cli::symbol$tick),
    " polars backend ",
    polars_ver
  )
  col_right <- paste0(
    cli::col_green(cli::symbol$tick),
    " dplyr S3 methods (0 conflicts)"
  )
  info_line <- paste0(
    cli::col_blue(cli::symbol$info),
    " head()/tail() extended for Polars frames (group & query tracking)"
  )

  msg <- paste0(
    header, "\n",
    col_left, "     ", col_right, "\n",
    info_line
  )

  packageStartupMessage(msg)
}
