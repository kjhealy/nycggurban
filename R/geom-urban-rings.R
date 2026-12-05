#' Graded concentric-ring symbols on a regular lattice
#'
#' Draws the personal income symbol of the *Urban Atlas*: a ring of fixed
#' diameter in every lattice cell, filled in by further concentric rings as
#' the class of the cell rises, and then by a solid disc that grows until
#' only the outer ring remains around it. The default has seven levels.
#'
#' @section Aesthetics:
#' `geom_urban_rings()` understands the following aesthetics. Required
#' aesthetics are in bold.
#'
#' - **`x`**, **`y`**: the cell centre.
#' - **`level`**: the class of the cell, a whole number from 1 to
#'   `length(discs)`. Map a continuous variable with [scale_level_binned()]
#'   or a factor with [scale_level_discrete()].
#' - `colour`: the ink. The default is the income ink of the `"brick"`
#'   palette. See [urban_inks()].
#' - `alpha`
#'
#' @inheritParams geom_urban_disc
#' @param rings A list with one element per level: the radii of the inner
#'   rings of that level, as fractions of half the pitch. Use `numeric()` for
#'   a level without inner rings.
#' @param discs The radius of the central disc for each level, as a fraction
#'   of half the pitch. Use `0` for a level without a disc.
#' @param ring,stroke Radius and line width of the outer ring, as fractions
#'   of half the pitch.
#' @param inner_stroke Line width of the inner rings, as a fraction of half
#'   the pitch.
#'
#' @return A ggplot2 layer.
#' @seealso [geom_urban_disc()] for the density symbol, which this layer is
#'   designed to be printed over.
#' @export
#' @examples
#' library(ggplot2)
#'
#' cells <- expand.grid(x = 1:8, y = 1:6)
#' cells$income <- 120 * exp(-((cells$x - 6)^2 + (cells$y - 4)^2) / 8)
#'
#' ggplot(cells, aes(x, y, level = income)) +
#'   geom_urban_rings() +
#'   scale_level_binned(breaks = c(1, 5, 10, 20, 40, 60, 90)) +
#'   coord_equal()
geom_urban_rings <- function(
  mapping = NULL,
  data = NULL,
  stat = "identity",
  position = "identity",
  ...,
  pitch = NULL,
  rings = urban_ring_steps$rings,
  discs = urban_ring_steps$discs,
  ring = 0.88,
  stroke = 0.09,
  inner_stroke = 0.065,
  overprint = FALSE,
  na.rm = TRUE,
  show.legend = NA,
  inherit.aes = TRUE
) {
  if (length(rings) != length(discs)) {
    cli::cli_abort(
      "{.arg rings} and {.arg discs} must have one element per level, but have {length(rings)} and {length(discs)}."
    )
  }
  check_overprint_mode(overprint)
  ggplot2::layer(
    geom = GeomUrbanRings,
    mapping = mapping,
    data = data,
    stat = stat,
    position = position,
    show.legend = show.legend,
    inherit.aes = inherit.aes,
    params = list(
      pitch = pitch,
      rings = rings,
      discs = discs,
      ring = ring,
      stroke = stroke,
      inner_stroke = inner_stroke,
      overprint = overprint,
      na.rm = na.rm,
      ...
    )
  )
}

#' @rdname geom_urban_rings
#' @format NULL
#' @usage NULL
#' @export
GeomUrbanRings <- ggplot2::ggproto(
  "GeomUrbanRings",
  ggplot2::Geom,
  required_aes = c("x", "y", "level"),
  default_aes = ggplot2::aes(
    colour = ink_palettes$brick[["income"]],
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
    rings = urban_ring_steps$rings,
    discs = urban_ring_steps$discs,
    ring = 0.88,
    stroke = 0.09,
    inner_stroke = 0.065,
    overprint = FALSE
  ) {
    check_levels(data$level, discs)
    check_overprint(overprint, coord)
    frame <- symbol_frame(data, panel_params, coord, pitch)
    symbol_grob(frame, data, overprint, function(x, y, rx, ry) {
      ring_loops(
        x,
        y,
        rx,
        ry,
        level = data$level,
        rings = rings,
        discs = discs,
        ring = ring,
        stroke = stroke,
        inner_stroke = inner_stroke
      )
    })
  },

  draw_key = function(data, params, size) {
    draw_key_urban_rings(data, params, size)
  }
)

#' Legend key for ring symbols
#'
#' Draws the [geom_urban_rings()] symbol for one level, sized to the key.
#'
#' @inheritParams ggplot2::draw_key
#' @return A grid grob.
#' @export
draw_key_urban_rings <- function(data, params, size) {
  discs <- params$discs %||% urban_ring_steps$discs
  if (is.null(data$level) || is.na(data$level)) {
    return(grid::nullGrob())
  }
  check_levels(data$level, discs)
  loops <- ring_loops(
    x = 0,
    y = 0,
    rx = 0.45,
    ry = 0.45,
    level = data$level,
    rings = params$rings %||% urban_ring_steps$rings,
    discs = discs,
    ring = params$ring %||% 0.88,
    stroke = params$stroke %||% 0.09,
    inner_stroke = params$inner_stroke %||% 0.065
  )
  symbol_key(loops, data, ink_palettes$brick[["income"]])
}

# Ring mid-radii and disc radii measured from the legend of the 1966 personal
# income plate, as fractions of half the pitch.
urban_ring_steps <- list(
  rings = list(
    0.26,
    c(0.28, 0.44),
    c(0.28, 0.45, 0.62),
    c(0.27, 0.42, 0.61, 0.74),
    c(0.44, 0.64, 0.76),
    c(0.64, 0.77),
    numeric()
  ),
  discs = c(0, 0, 0, 0, 0.32, 0.52, 0.67)
)

# Every ring is two loops, its outer and inner edge; the disc is one. Filled
# with the even-odd rule, nested loops alternate between ink and paper.
ring_loops <- function(
  x,
  y,
  rx,
  ry,
  level,
  rings,
  discs,
  ring,
  stroke,
  inner_stroke,
  n = 48
) {
  radii <- lapply(seq_along(discs), function(k) {
    inner <- rings[[k]]
    c(
      ring + stroke / 2,
      ring - stroke / 2,
      inner + inner_stroke / 2,
      inner - inner_stroke / 2,
      discs[[k]][discs[[k]] > 0]
    )
  })
  cell <- seq_along(x)
  counts <- lengths(radii)[level]
  circle_loops(
    loop_cell = rep(cell, times = counts),
    loop_r = unlist(radii[level]),
    x,
    y,
    rx,
    ry,
    n
  )
}
