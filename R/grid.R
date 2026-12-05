#' Build a square lattice of cells
#'
#' `urban_grid()` covers a spatial object with square cells, the unit of
#' observation in the *Urban Atlas*. The lattice is anchored at whole
#' multiples of the pitch, so grids built for different areas in the same
#' coordinate reference system register with one another.
#'
#' @param x An `sf`, `sfc`, or `bbox` object in a projected coordinate
#'   reference system.
#' @param pitch The side of a cell in metres, or a [units::units] object. The
#'   default, 250 m, is the cell of the original atlas. It is converted to the
#'   units of the coordinate reference system of `x`.
#'
#' @return An `sf` object with one square polygon per cell and the columns
#'   `cell` (an identifier) and `x` and `y` (the cell centre). The pitch, in
#'   the units of the coordinate reference system, is stored in the `"pitch"`
#'   attribute.
#' @seealso [urban_aggregate()] to move data onto the cells.
#' @export
#' @examples
#' area <- sf::st_as_sfc(sf::st_bbox(
#'   c(xmin = 583000, ymin = 4506000, xmax = 585000, ymax = 4507500),
#'   crs = 32618
#' ))
#' urban_grid(area)
urban_grid <- function(x, pitch = 250) {
  check_spatial(x)
  crs <- sf::st_crs(x)
  size <- pitch_in_crs_units(pitch, crs)

  bbox <- sf::st_bbox(x)
  # The tolerance keeps an extent that already sits on the lattice, such as
  # an urban_panel(), from gaining a row or column through rounding error.
  tolerance <- 1e-6
  origin <- floor(bbox[c("xmin", "ymin")] / size + tolerance) * size
  n <- pmax(
    ceiling((bbox[c("xmax", "ymax")] - origin) / size - tolerance),
    1
  )

  cells <- sf::st_make_grid(
    sf::st_as_sfc(bbox),
    cellsize = size,
    offset = unname(origin),
    n = unname(n)
  )
  # st_make_grid() fills each row from west to east, starting in the south.
  column <- rep(seq_len(n[[1]]), times = n[[2]])
  row <- rep(seq_len(n[[2]]), each = n[[1]])
  grid <- sf::st_sf(
    cell = seq_along(cells),
    x = origin[[1]] + (column - 0.5) * size,
    y = origin[[2]] + (row - 0.5) * size,
    geometry = cells
  )
  attr(grid, "pitch") <- size
  grid
}

#' Move polygon data onto a lattice of cells
#'
#' `urban_aggregate()` transfers numeric variables from polygons, such as
#' census blocks or tracts, to the cells made by [urban_grid()]. Counts on
#' equal-area cells read as densities, which is why the *Urban Atlas* maps
#' totals per cell.
#'
#' @param x An `sf` object of polygons.
#' @param grid A lattice made by [urban_grid()]. `x` is transformed to its
#'   coordinate reference system if the two differ.
#' @param cols Names of the numeric columns of `x` to transfer.
#' @param type `"extensive"` for totals such as population, which are divided
#'   among cells and summed. `"intensive"` for rates and averages such as
#'   median income, which are averaged within each cell.
#' @param method `"area"` splits each polygon among the cells it overlaps, in
#'   proportion to area. `"centroid"` assigns each polygon whole to the cell
#'   that contains a point on its surface. It is faster, and suits polygons
#'   much smaller than a cell.
#'
#' @return The cells of `grid` that received data, as an `sf` object with the
#'   columns of `grid` and one column for each of `cols`. The `"pitch"`
#'   attribute of `grid` is kept.
#' @seealso [geom_urban_disc()] to draw the result.
#' @export
#' @examples
#' blocks <- sf::st_make_grid(
#'   sf::st_as_sfc(sf::st_bbox(
#'     c(xmin = 583000, ymin = 4506000, xmax = 584000, ymax = 4507000),
#'     crs = 32618
#'   )),
#'   cellsize = 100
#' )
#' blocks <- sf::st_sf(people = seq_along(blocks), geometry = blocks)
#'
#' grid <- urban_grid(blocks)
#' urban_aggregate(blocks, grid, "people")
urban_aggregate <- function(
  x,
  grid,
  cols,
  type = c("extensive", "intensive"),
  method = c("area", "centroid")
) {
  type <- rlang::arg_match(type)
  method <- rlang::arg_match(method)
  check_aggregate_inputs(x, grid, cols)

  if (sf::st_crs(x) != sf::st_crs(grid)) {
    x <- sf::st_transform(x, sf::st_crs(grid))
  }
  pieces <- switch(
    method,
    area = area_pieces(x, grid, cols, type),
    centroid = centroid_pieces(x, grid, cols)
  )
  values <- combine_pieces(pieces, cols, type)

  out <- grid[match(rownames(values), grid$cell), ]
  out[cols] <- as.data.frame(values)
  out <- out[c(setdiff(names(out), "geometry"), "geometry")]
  rownames(out) <- NULL
  attr(out, "pitch") <- attr(grid, "pitch")
  out
}

# One row per polygon-cell overlap, with the weight that overlap carries.
area_pieces <- function(x, grid, cols, type) {
  source <- x[cols]
  source$.source_area <- as.numeric(sf::st_area(source))
  source <- sf::st_set_agr(source, "constant")
  cells <- sf::st_set_agr(grid["cell"], "constant")
  pieces <- sf::st_intersection(source, cells)

  area <- as.numeric(sf::st_area(pieces))
  pieces <- sf::st_drop_geometry(pieces)
  pieces$.weight <- switch(
    type,
    extensive = area / pieces$.source_area,
    intensive = area
  )
  pieces[area > 0, , drop = FALSE]
}

centroid_pieces <- function(x, grid, cols) {
  points <- sf::st_point_on_surface(sf::st_geometry(x))
  hits <- sf::st_intersects(points, grid)
  first <- vapply(hits, \(i) if (length(i) == 0) NA_integer_ else i[[1]], 1L)

  pieces <- sf::st_drop_geometry(x)[cols]
  pieces$cell <- grid$cell[first]
  pieces$.weight <- 1
  pieces[!is.na(pieces$cell), , drop = FALSE]
}

combine_pieces <- function(pieces, cols, type) {
  values <- as.matrix(pieces[cols])
  weighted <- rowsum(values * pieces$.weight, pieces$cell, na.rm = TRUE)
  if (type == "extensive") {
    return(weighted)
  }
  weights <- rowsum((!is.na(values)) * pieces$.weight, pieces$cell)
  weighted / weights
}

pitch_in_crs_units <- function(pitch, crs, call = rlang::caller_env()) {
  if (is.na(crs) || sf::st_is_longlat(crs)) {
    cli::cli_abort(
      c(
        "{.arg x} must have a projected coordinate reference system.",
        i = "Use {.fn sf::st_transform} first, for example to EPSG:2263 for New York City."
      ),
      call = call
    )
  }
  if (!inherits(pitch, "units")) {
    if (
      !is.numeric(pitch) || length(pitch) != 1 || is.na(pitch) || pitch <= 0
    ) {
      cli::cli_abort(
        "{.arg pitch} must be a single positive number or a {.cls units} object.",
        call = call
      )
    }
    pitch <- units::set_units(pitch, "m", mode = "standard")
  }
  as.numeric(units::set_units(pitch, crs$ud_unit, mode = "standard"))
}

check_spatial <- function(
  x,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  if (!inherits(x, c("sf", "sfc", "bbox"))) {
    cli::cli_abort(
      "{.arg {arg}} must be an {.cls sf}, {.cls sfc}, or {.cls bbox} object, not {.obj_type_friendly {x}}.",
      call = call
    )
  }
  invisible(x)
}

check_aggregate_inputs <- function(x, grid, cols, call = rlang::caller_env()) {
  if (!inherits(x, "sf")) {
    cli::cli_abort(
      "{.arg x} must be an {.cls sf} object, not {.obj_type_friendly {x}}.",
      call = call
    )
  }
  if (!inherits(grid, "sf") || !"cell" %in% names(grid)) {
    cli::cli_abort(
      "{.arg grid} must be a lattice made by {.fn urban_grid}.",
      call = call
    )
  }
  missing <- setdiff(cols, names(x))
  if (length(missing) > 0) {
    cli::cli_abort(
      "Can't find column{?s} {.field {missing}} in {.arg x}.",
      call = call
    )
  }
  not_numeric <- cols[!vapply(sf::st_drop_geometry(x)[cols], is.numeric, TRUE)]
  if (length(not_numeric) > 0) {
    cli::cli_abort(
      "Column{?s} {.field {not_numeric}} must be numeric.",
      call = call
    )
  }
  invisible(TRUE)
}
