# Overprinting: a layer printed as a second ink over those beneath it, so that
# overlapping inks darken (the multiply blend mode).
#
# A grob cannot multiply itself against what is already on the page. grid
# blends a group only with a destination that is given to it. So the symbol
# geoms just mark their grobs, and coord_urban(), which draws the whole panel,
# puts each marked layer in a group whose destination is everything beneath.

# Compose the grobs of a panel, bottom first, into overprint groups.
compose_overprints <- function(grobs) {
  composed <- list()
  for (grob in grobs) {
    if (is_overprint(grob) && length(composed) > 0) {
      beneath <- grid::gTree(children = do.call(grid::gList, composed))
      op <- overprint_mode(grob$overprint)
      composed <- list(grid::groupGrob(grob, op = op, dst = beneath))
    } else {
      composed <- c(composed, list(grob))
    }
  }
  composed
}

is_overprint <- function(grob) {
  inherits(grob, "urban_symbols") && !isFALSE(grob$overprint)
}

# The blend modes that darken or mix two inks. `TRUE` means multiply.
overprint_modes <- c(
  "multiply",
  "darken",
  "overlay",
  "soft.light",
  "hard.light",
  "color.burn",
  "exclusion",
  "difference"
)

overprint_mode <- function(overprint) {
  if (isTRUE(overprint)) "multiply" else overprint
}

check_overprint_mode <- function(overprint, call = rlang::caller_env()) {
  if (isTRUE(overprint) || isFALSE(overprint)) {
    return(invisible(overprint))
  }
  if (!is.character(overprint) || length(overprint) != 1) {
    cli::cli_abort(
      "{.arg overprint} must be `TRUE`, `FALSE`, or the name of a blend mode.",
      call = call
    )
  }
  rlang::arg_match0(overprint, overprint_modes, "overprint", error_call = call)
  invisible(overprint)
}

# Wrap a coordinate system so that its panels compose overprinted layers.
overprint_coord <- function(coord) {
  ggplot2::ggproto(
    "CoordUrban",
    coord,
    draw_panel = function(self, panel, params, theme) {
      ggplot2::ggproto_parent(coord, self)$draw_panel(
        compose_overprints(panel),
        params,
        theme
      )
    }
  )
}

check_overprint <- function(overprint, coord) {
  if (!isFALSE(overprint) && !inherits(coord, "CoordUrban")) {
    cli::cli_warn(
      c(
        "{.code overprint = TRUE} has no effect without {.fn coord_urban}.",
        i = "Add {.code coord_urban()} to the plot to print inks over one another."
      ),
      .frequency = "regularly",
      .frequency_id = "nycggurban_overprint_coord"
    )
  }
  invisible(overprint)
}
