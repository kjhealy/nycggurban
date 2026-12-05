#' Square map panels at a fixed scale
#'
#' The plates of the *Urban Atlas* are square panels of 80 by 80 cells, each
#' covering 20 km at a scale of 1:48,000, so that every city is seen at the
#' same size. `urban_panel()` makes the extent of such a panel, snapped to the
#' lattice. `coord_urban()` sets a plot to that extent, and
#' `urban_panel_size()` gives the size at which to save the plot so that the
#' panel is at true scale.
#'
#' @param x,y A corner or the centre of the panel, in the units of `crs`.
#' @param cells The number of cells along each side of the panel.
#' @param pitch The side of a cell in metres, or a [units::units] object.
#' @param crs The coordinate reference system. The default, EPSG:2263, is the
#'   state plane system used for New York City.
#' @param anchor Whether `x` and `y` give the `"southwest"` corner or the
#'   `"centre"` of the panel.
#'
#' @return `urban_panel()` returns a `bbox` object, with the pitch in the
#'   units of `crs` in its `"pitch"` attribute.
#' @export
#' @examples
#' west <- urban_panel(963000, 172000)
#' west
#'
#' # The neighbouring panel to the east shares an edge.
#' east <- urban_panel(west[["xmax"]], west[["ymin"]])
#'
#' urban_panel_size(west)
urban_panel <- function(
  x,
  y,
  cells = 80,
  pitch = 250,
  crs = 2263,
  anchor = c("southwest", "centre")
) {
  anchor <- rlang::arg_match(anchor)
  crs <- sf::st_crs(crs)
  size <- pitch_in_crs_units(pitch, crs)
  span <- cells * size
  if (anchor == "centre") {
    x <- x - span / 2
    y <- y - span / 2
  }
  xmin <- round(x / size) * size
  ymin <- round(y / size) * size
  panel <- sf::st_bbox(
    c(xmin = xmin, ymin = ymin, xmax = xmin + span, ymax = ymin + span),
    crs = crs
  )
  attr(panel, "pitch") <- size
  panel
}

#' @rdname urban_panel
#' @param panel A panel made by `urban_panel()`, or any `bbox`, `sf`, or
#'   `sfc` object. For `coord_urban()` the default, `NULL`, gives a Cartesian
#'   coordinate system instead, for charts.
#' @param ... Other arguments passed on to [ggplot2::coord_sf()], or to
#'   [ggplot2::coord_cartesian()] when `panel` is `NULL`.
#' @return `coord_urban()` returns a ggplot2 coordinate system. It is also
#'   what prints a layer over those beneath it when the layer has
#'   `overprint = TRUE`; see [geom_urban_disc()].
#' @export
coord_urban <- function(panel = NULL, ...) {
  if (is.null(panel)) {
    return(overprint_coord(ggplot2::coord_cartesian(...)))
  }
  check_spatial(panel)
  box <- sf::st_bbox(panel)
  overprint_coord(ggplot2::coord_sf(
    xlim = unname(box[c("xmin", "xmax")]),
    ylim = unname(box[c("ymin", "ymax")]),
    crs = sf::st_crs(box),
    datum = NA,
    expand = FALSE,
    ...
  ))
}

#' @rdname urban_panel
#' @param scale The denominator of the map scale. The default is the
#'   1:48,000 of the original atlas.
#' @param margin Extra width and height for margins, legend, and caption, in
#'   the units of the result.
#' @param units The units of the result: `"in"`, `"cm"`, or `"mm"`.
#' @return `urban_panel_size()` returns a named numeric vector, `width` and
#'   `height`, suitable for [ggplot2::ggsave()].
#' @export
urban_panel_size <- function(
  panel,
  scale = 48000,
  margin = c(0, 0),
  units = c("in", "cm", "mm")
) {
  units <- rlang::arg_match(units)
  check_spatial(panel)
  box <- sf::st_bbox(panel)
  crs <- sf::st_crs(box)
  # Metres per unit of the coordinate reference system.
  metre <- 1 / pitch_in_crs_units(1, crs)
  ground <- c(
    width = unname(box[["xmax"]] - box[["xmin"]]),
    height = unname(box[["ymax"]] - box[["ymin"]])
  ) *
    metre
  per_metre <- c("in" = 100 / 2.54, cm = 100, mm = 1000)[[units]]
  ground / scale * per_metre + rep_len(margin, 2)
}
