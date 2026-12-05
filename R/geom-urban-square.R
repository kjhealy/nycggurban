#' Square land-use symbols on a regular lattice
#'
#' Draws the land-use symbols of the *Urban Atlas*: a square in each lattice
#' cell, whose style tells one category of land from another. The squares
#' share the lattice of [geom_urban_disc()] and are designed to be printed
#' with it.
#'
#' @section Styles:
#' The `style` aesthetic takes one of five names. The plate of 1966 used them
#' as follows.
#'
#' - `"outline"`: a thin outline. Industrial land in the built ink, and
#'   airports and cemeteries in the open ink.
#' - `"frame"`: a heavy outline. Commercial land.
#' - `"fill"`: a solid square. Parks.
#' - `"hollow"`: a solid square with a small open centre. Large institutions.
#' - `"quarter"`: a thin outline with one quarter filled. Institutions.
#'
#' @section Aesthetics:
#' `geom_urban_square()` understands the following aesthetics. Required
#' aesthetics are in bold.
#'
#' - **`x`**, **`y`**: the cell centre.
#' - `style`: the style of the square. [scale_style_discrete()] maps a
#'   factor to styles. Give the styles of each category with
#'   [scale_style_manual()]. The default is `"outline"`.
#' - `colour`: the ink. The default is the built ink of the `"brick"`
#'   palette. See [urban_inks()].
#' - `alpha`
#'
#' @inheritParams geom_urban_disc
#' @param side The side of the square, as a fraction of the pitch.
#' @param na.rm If `TRUE`, the default, cells with a missing `style` are
#'   dropped silently.
#'
#' @return A ggplot2 layer.
#' @seealso [scale_style_manual()] to assign styles to categories.
#' @export
#' @examples
#' library(ggplot2)
#'
#' cells <- expand.grid(x = 1:5, y = 1:3)
#' cells$use <- rep(c("Industrial", "Commercial", "Park"), 5)
#'
#' ggplot(cells, aes(x, y, style = use, colour = use)) +
#'   geom_urban_square() +
#'   scale_style_manual(
#'     values = c(Industrial = "outline", Commercial = "frame", Park = "fill")
#'   ) +
#'   scale_colour_manual(
#'     values = c(
#'       Industrial = urban_inks()[["built"]],
#'       Commercial = urban_inks()[["built"]],
#'       Park = urban_inks()[["open"]]
#'     )
#'   ) +
#'   coord_equal()
geom_urban_square <- function(
  mapping = NULL,
  data = NULL,
  stat = "identity",
  position = "identity",
  ...,
  pitch = NULL,
  side = 0.91,
  overprint = FALSE,
  na.rm = TRUE,
  show.legend = NA,
  inherit.aes = TRUE
) {
  check_overprint_mode(overprint)
  ggplot2::layer(
    geom = GeomUrbanSquare,
    mapping = mapping,
    data = data,
    stat = stat,
    position = position,
    show.legend = show.legend,
    inherit.aes = inherit.aes,
    params = list(
      pitch = pitch,
      side = side,
      overprint = overprint,
      na.rm = na.rm,
      ...
    )
  )
}

#' @rdname geom_urban_square
#' @format NULL
#' @usage NULL
#' @export
GeomUrbanSquare <- ggplot2::ggproto(
  "GeomUrbanSquare",
  ggplot2::Geom,
  required_aes = c("x", "y"),
  non_missing_aes = "style",
  default_aes = ggplot2::aes(
    style = "outline",
    colour = ink_palettes$brick[["built"]],
    alpha = NA
  ),

  setup_params = function(data, params) {
    params$pitch <- params$pitch %||% lattice_pitch(data$x, data$y)
    params
  },

  setup_data = function(data, params) {
    symbol_extent(data, params)
  },

  draw_panel = function(
    data,
    panel_params,
    coord,
    pitch = 1,
    side = 0.91,
    overprint = FALSE
  ) {
    check_styles(data$style)
    check_overprint(overprint, coord)
    frame <- symbol_frame(data, panel_params, coord, pitch)
    symbol_grob(frame, data, overprint, function(x, y, rx, ry) {
      style_loops(x, y, rx, ry, style = data$style, side = side)
    })
  },

  draw_key = function(data, params, size) {
    draw_key_urban_square(data, params, size)
  }
)

#' Legend key for square symbols
#'
#' Draws the [geom_urban_square()] symbol for one style, sized to the key.
#'
#' @inheritParams ggplot2::draw_key
#' @return A grid grob.
#' @export
draw_key_urban_square <- function(data, params, size) {
  style <- data$style %||% "outline"
  if (is.na(style)) {
    return(grid::nullGrob())
  }
  check_styles(style)
  loops <- style_loops(
    x = 0,
    y = 0,
    rx = 0.45,
    ry = 0.45,
    style = style,
    side = params$side %||% 0.91
  )
  symbol_key(loops, data, ink_palettes$brick[["built"]])
}

# Squares for each style as rows of centre offset (dx, dy) and half-side, in
# units of the half-side of the full square. Line widths were measured from
# the 1966 land-use plate.
square_styles <- function() {
  thin <- 0.12
  heavy <- 0.35
  inside <- 1 - thin
  list(
    outline = rbind(c(0, 0, 1), c(0, 0, inside)),
    frame = rbind(c(0, 0, 1), c(0, 0, 1 - heavy)),
    fill = rbind(c(0, 0, 1)),
    hollow = rbind(c(0, 0, 1), c(0, 0, 0.27)),
    quarter = rbind(
      c(0, 0, 1),
      c(0, 0, inside),
      c(-inside / 2, inside / 2, inside / 2)
    )
  )
}

style_loops <- function(x, y, rx, ry, style, side) {
  shapes <- square_styles()[style]
  counts <- vapply(shapes, nrow, 1L)
  squares <- do.call(rbind, shapes) * side
  square_loops(
    loop_cell = rep(seq_along(x), times = counts),
    loop_dx = squares[, 1],
    loop_dy = squares[, 2],
    loop_half = squares[, 3],
    x,
    y,
    rx,
    ry
  )
}

check_styles <- function(style, call = rlang::caller_env()) {
  known <- names(square_styles())
  bad <- setdiff(unique(style), known)
  if (length(bad) > 0) {
    cli::cli_abort(
      c(
        "The {.field style} aesthetic must be one of {.or {.val {known}}}.",
        x = "Can't draw {.val {bad}}.",
        i = "Use {.fn scale_style_manual} to give the style of each category."
      ),
      call = call
    )
  }
  invisible(style)
}
