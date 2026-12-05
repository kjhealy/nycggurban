#' New York City base map
#'
#' `layer_urban_base()` draws the base map that sits under the symbols of a
#' plate: the shoreline and the street network, in the single tan ink of the
#' original topographic sheets. Streets are the land-based segments of the
#' LION file, so offshore lines such as ferry routes, and tunnels under the
#' rivers, do not appear. The layer draws highways, bridges, and ramps
#' slightly heavier than local streets.
#'
#' The layer needs the nycmaps and nyclion packages. Building the
#' street layer takes some seconds the first time. The layer then caches it
#' in the user cache directory of this package.
#'
#' @param bbox An `sf`, `sfc`, or `bbox` object. The layer crops the base map
#'   to its bounding box, which keeps plots of part of the city fast. The
#'   default, `NULL`, draws the whole city.
#' @param strength How strongly the base map is drawn. `1` is a quiet base
#'   that sits behind the symbols. Larger values give heavier, darker lines.
#' @param shoreline,streets Whether to draw each feature.
#' @param palette The ink palette, passed to [urban_inks()].
#' @param refresh If `TRUE`, rebuild the cached street layer, for example
#'   after a LION update.
#'
#' @return A list of ggplot2 layers.
#' @export
#' @examples
#' \dontrun{
#' library(ggplot2)
#' ggplot() +
#'   layer_urban_base(strength = 1.5) +
#'   theme_urban()
#' }
layer_urban_base <- function(
  bbox = NULL,
  strength = 1,
  shoreline = TRUE,
  streets = TRUE,
  palette = NULL,
  refresh = FALSE
) {
  if (!is.numeric(strength) || length(strength) != 1 || strength <= 0) {
    cli::cli_abort("{.arg strength} must be a single positive number.")
  }
  if (!is.null(bbox)) {
    check_spatial(bbox)
  }
  colour <- base_ink(urban_inks(palette)[["base"]], strength)
  layers <- list()

  if (streets) {
    lines <- crop_to(base_streets(refresh), bbox)
    major <- lines$major
    layers <- c(
      layers,
      base_layer(lines[!major, ], colour, 0.12 * strength),
      base_layer(lines[major, ], colour, 0.25 * strength)
    )
  }
  if (shoreline) {
    rlang::check_installed("nycmaps", reason = "to draw the shoreline.")
    coast <- nycmaps::nyc_shoclip_sf["geometry"]
    coast <- coast[!sf::st_is_empty(coast), ]
    layers <- c(
      layers,
      base_layer(crop_to(coast, bbox), colour, 0.3 * strength)
    )
  }
  layers
}

base_layer <- function(data, colour, linewidth) {
  if (nrow(data) == 0) {
    return(list())
  }
  list(ggplot2::geom_sf(
    data = data,
    colour = colour,
    linewidth = linewidth,
    inherit.aes = FALSE
  ))
}

# Land-based LION street segments, flagged by whether they are major roads.
# The result is cached, because the land filter takes some seconds.
base_streets <- function(refresh = FALSE) {
  path <- file.path(
    tools::R_user_dir("nycggurban", "cache"),
    "base-streets.rds"
  )
  if (!refresh && file.exists(path)) {
    return(readRDS(path))
  }
  rlang::check_installed(
    c("nyclion", "nycmaps"),
    reason = "to draw the street base map."
  )
  streets <- build_base_streets(nyclion::nyc_lion_sf, nycmaps::nyc_boros_sf)
  dir.create(dirname(path), showWarnings = FALSE, recursive = TRUE)
  saveRDS(streets, path)
  streets
}

# Keep generic streets ("0"), addressable place names ("A"), and private
# streets ("6"). This drops ferry routes, railroads, shorelines, boundaries,
# and paths. Faux ("F"), suppressed ("S"), and terminator ("T") segments are
# artefacts of the file. The land mask is generous, so that coastal streets
# and bridge landfalls stay. Roadway type 4 is a tunnel; types 2, 3, and 9
# are highways, bridges, and ramps.
build_base_streets <- function(lion, boroughs) {
  code <- function(column) trimws(as.character(lion[[column]]))
  keep <- code("feature_typ") %in%
    c("0", "A", "6") &
    !code("segment_typ") %in% c("F", "S", "T") &
    !code("rw_type") %in% "4"

  streets <- sf::st_sf(
    major = code("rw_type")[keep] %in% c("2", "3", "9"),
    geometry = sf::st_geometry(lion)[keep]
  )
  land <- sf::st_buffer(
    sf::st_simplify(sf::st_union(sf::st_geometry(boroughs)), dTolerance = 200),
    100
  )
  if (sf::st_crs(land) != sf::st_crs(streets)) {
    land <- sf::st_transform(land, sf::st_crs(streets))
  }
  sf::st_filter(streets, land, .predicate = sf::st_intersects)
}

crop_to <- function(x, bbox) {
  if (is.null(bbox)) {
    return(x)
  }
  box <- sf::st_as_sfc(sf::st_bbox(bbox))
  if (sf::st_crs(box) != sf::st_crs(x)) {
    box <- sf::st_transform(box, sf::st_crs(x))
  }
  x <- sf::st_set_agr(x, "constant")
  sf::st_crop(x, sf::st_bbox(box))
}

# Darken the base ink as the strength rises above 1.
base_ink <- function(colour, strength) {
  amount <- min(max((strength - 1) * 0.3, 0), 0.6)
  grDevices::colorRampPalette(c(colour, "#3B2F26"))(101)[[
    round(amount * 100) + 1
  ]]
}
