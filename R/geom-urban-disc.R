#' Graded disc symbols on a regular lattice
#'
#' Draws the residential population density symbol of the *Urban Atlas*: a
#' ring of fixed diameter in every lattice cell, with a centred disc whose size
#' steps up with the class of the cell. The highest class is a solid disc.
#' Symbol sizes are in data units, so the symbols fill their cells at any
#' output size.
#'
#' The symbols also work away from maps, as a graded alternative to a heat
#' map: on any lattice of `x` and `y` values, including discrete ones, each
#' symbol is the largest that fits its cell. Use `stat = "sum"` to count
#' observations in the cells of two discrete variables, or `stat = "bin_2d"`
#' to bin two continuous ones.
#'
#' @section Aesthetics:
#' `geom_urban_disc()` understands the following aesthetics. Required
#' aesthetics are in bold.
#'
#' - **`x`**, **`y`**: the cell centre.
#' - **`level`**: the class of the cell, a whole number from 1 to
#'   `length(steps)`. Map a continuous variable with [scale_level_binned()] or
#'   a factor with [scale_level_discrete()].
#' - `colour`: the ink. The default is the density ink of the `"brick"`
#'   palette. See [urban_inks()].
#' - `alpha`
#'
#' @inheritParams ggplot2::layer
#' @inheritParams ggplot2::geom_point
#' @param pitch The distance between neighbouring cell centres, in data units:
#'   one number, or two for a lattice spaced differently along `x` and `y`.
#'   The default, `NULL`, uses the smallest gap between distinct values on
#'   each axis.
#' @param steps Disc radius for each level, as a fraction of half the pitch.
#'   A step that reaches the ring is drawn as a solid disc.
#' @param ring,stroke Radius and line width of the ring, as fractions of half
#'   the pitch.
#' @param overprint If `TRUE`, the layer is printed over what lies beneath it
#'   as a second ink would be: overlapping inks darken (the multiply blend
#'   mode). Two saturated inks multiply to a colour close to black. For a
#'   different mix, give the name of another blend mode: `"darken"`,
#'   `"overlay"`, `"soft.light"`, `"hard.light"`, `"color.burn"`,
#'   `"exclusion"`, or `"difference"`. The plot must use [coord_urban()],
#'   which composes the layers. The graphics device must support
#'   compositing, as those of the ragg package and `cairo_pdf()` do.
#' @param na.rm If `TRUE`, the default, cells with a missing `level` are
#'   dropped silently. A cell below the lowest class has no symbol in the
#'   *Urban Atlas*, so missing levels are expected.
#'
#' @return A ggplot2 layer.
#' @seealso [scale_level_binned()] to class a continuous variable.
#'   [geom_urban_rings()] and [geom_urban_square()] for the other symbols.
#' @export
#' @examples
#' library(ggplot2)
#'
#' cells <- expand.grid(x = 1:8, y = 1:6)
#' cells$people <- 4000 * exp(-((cells$x - 3)^2 + (cells$y - 3)^2) / 6)
#'
#' ggplot(cells, aes(x, y, level = people)) +
#'   geom_urban_disc() +
#'   scale_level_binned(breaks = c(50, 200, 500, 1200, 3600)) +
#'   coord_equal()
#'
#' # Counts for two discrete variables
#' ggplot(diamonds, aes(cut, clarity)) +
#'   geom_urban_disc(aes(level = after_stat(n)), stat = "sum") +
#'   scale_level_binned(breaks = c(1, 500, 1500, 3000, 4500))
geom_urban_disc <- function(
  mapping = NULL,
  data = NULL,
  stat = "identity",
  position = "identity",
  ...,
  pitch = NULL,
  steps = c(0.05, 0.31, 0.50, 0.63, 0.93),
  ring = 0.88,
  stroke = 0.09,
  overprint = FALSE,
  na.rm = TRUE,
  show.legend = NA,
  inherit.aes = TRUE
) {
  check_overprint_mode(overprint)
  ggplot2::layer(
    geom = GeomUrbanDisc,
    mapping = mapping,
    data = data,
    stat = stat,
    position = position,
    show.legend = show.legend,
    inherit.aes = inherit.aes,
    params = list(
      pitch = pitch,
      steps = steps,
      ring = ring,
      stroke = stroke,
      overprint = overprint,
      na.rm = na.rm,
      ...
    )
  )
}

#' @rdname geom_urban_disc
#' @format NULL
#' @usage NULL
#' @export
GeomUrbanDisc <- ggplot2::ggproto(
  "GeomUrbanDisc",
  ggplot2::Geom,
  required_aes = c("x", "y", "level"),
  default_aes = ggplot2::aes(
    colour = ink_palettes$brick[["density"]],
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
    steps = c(0.05, 0.31, 0.50, 0.63, 0.93),
    ring = 0.88,
    stroke = 0.09,
    overprint = FALSE
  ) {
    check_levels(data$level, steps)
    check_overprint(overprint, coord)
    frame <- symbol_frame(data, panel_params, coord, pitch)
    symbol_grob(frame, data, overprint, function(x, y, rx, ry) {
      disc_loops(
        x,
        y,
        rx,
        ry,
        level = data$level,
        steps = steps,
        ring = ring,
        stroke = stroke
      )
    })
  },

  draw_key = function(data, params, size) {
    draw_key_urban_disc(data, params, size)
  }
)

#' Legend key for disc symbols
#'
#' Draws the [geom_urban_disc()] symbol for one level, sized to the key.
#'
#' @inheritParams ggplot2::draw_key
#' @return A grid grob.
#' @export
draw_key_urban_disc <- function(data, params, size) {
  steps <- params$steps %||% c(0.05, 0.31, 0.50, 0.63, 0.93)
  if (is.null(data$level) || is.na(data$level)) {
    return(grid::nullGrob())
  }
  check_levels(data$level, steps)
  loops <- disc_loops(
    x = 0,
    y = 0,
    rx = 0.45,
    ry = 0.45,
    level = data$level,
    steps = steps,
    ring = params$ring %||% 0.88,
    stroke = params$stroke %||% 0.09
  )
  symbol_key(loops, data, ink_palettes$brick[["density"]])
}

# Circle outlines for every cell, to be filled with the even-odd rule: the
# outer and inner edge of the ring, then the disc. A step that reaches the
# ring is one solid loop. Radii are fractions of the half-pitch `rx`, `ry`.
disc_loops <- function(x, y, rx, ry, level, steps, ring, stroke, n = 48) {
  cell <- seq_along(x)
  disc <- steps[level]
  solid <- disc >= ring - stroke / 2

  loop_cell <- c(cell[!solid], cell[!solid], cell)
  loop_r <- c(
    rep(ring + stroke / 2, sum(!solid)),
    rep(ring - stroke / 2, sum(!solid)),
    ifelse(solid, pmax(disc, ring + stroke / 2), disc)
  )
  circle_loops(loop_cell, loop_r, x, y, rx, ry, n)
}
