# Shared machinery for the lattice symbol geoms. Every symbol is a set of
# closed loops per cell, filled with the even-odd rule, with sizes given as
# fractions of half the lattice pitch.

# Cell centres and half-pitch lengths in panel (npc) coordinates. `pitch` is
# the lattice spacing along x and along y.
symbol_frame <- function(data, panel_params, coord, pitch) {
  pitch <- rep_len(pitch, 2)
  centre <- coord$transform(data, panel_params)
  east <- coord$transform(shift(data, "x", pitch[[1]] / 2), panel_params)
  north <- coord$transform(shift(data, "y", pitch[[2]] / 2), panel_params)
  list(
    x = centre$x,
    y = centre$y,
    rx = abs(east$x - centre$x),
    ry = abs(north$y - centre$y)
  )
}

# Give each cell its full extent, so that position scales leave room for the
# symbols at the edge of the lattice, as they do for tiles.
symbol_extent <- function(data, params) {
  pitch <- rep_len(params$pitch %||% lattice_pitch(data$x, data$y), 2)
  data$xmin <- data$x - pitch[[1]] / 2
  data$xmax <- data$x + pitch[[1]] / 2
  data$ymin <- data$y - pitch[[2]] / 2
  data$ymax <- data$y + pitch[[2]] / 2
  data
}

# A grob that works out its symbols when it is drawn. Only then is the shape
# of the panel known, and with it the largest round or square symbol that
# fits a cell: cells are square on a map, but need not be on a chart.
# `loops` is a function of the cell centres and half-sizes, all in npc.
symbol_grob <- function(frame, data, overprint, loops) {
  grob <- grid::gTree(
    frame = frame,
    loops = loops,
    fill = ggplot2::alpha(data$colour, data$alpha),
    cl = "urban_symbols"
  )
  overprint_grob(grob, overprint)
}

#' @exportS3Method grid::makeContent
makeContent.urban_symbols <- function(x) {
  width <- grid::convertWidth(grid::unit(1, "npc"), "mm", valueOnly = TRUE)
  height <- grid::convertHeight(grid::unit(1, "npc"), "mm", valueOnly = TRUE)
  half <- pmin(x$frame$rx * width, x$frame$ry * height)

  loops <- x$loops(x$frame$x, x$frame$y, half / width, half / height)
  path <- grid::pathGrob(
    loops$x,
    loops$y,
    id = loops$loop,
    pathId = loops$cell,
    rule = "evenodd",
    gp = grid::gpar(fill = x$fill, col = NA)
  )
  grid::setChildren(x, grid::gList(path))
}

# Legend key: one symbol, centred, in units of the smaller key dimension.
symbol_key <- function(loops, data, default_colour) {
  grid::pathGrob(
    grid::unit(0.5, "npc") + grid::unit(loops$x, "snpc"),
    grid::unit(0.5, "npc") + grid::unit(loops$y, "snpc"),
    id = loops$loop,
    rule = "evenodd",
    gp = grid::gpar(
      fill = ggplot2::alpha(data$colour %||% default_colour, data$alpha),
      col = NA
    )
  )
}

# Inks printed over one another darken, as on a press, when the layer is
# composited with the multiply operator.
overprint_grob <- function(grob, overprint) {
  if (!isTRUE(overprint)) {
    return(grob)
  }
  grid::groupGrob(grob, op = "multiply")
}

# Circles given as one radius per loop. Loops are sorted by cell, because
# grid needs the loops of a path to be contiguous.
circle_loops <- function(loop_cell, loop_r, x, y, rx, ry, n = 48) {
  rx <- rep_len(rx, length(x))
  ry <- rep_len(ry, length(x))
  order <- order(loop_cell)
  loop_cell <- loop_cell[order]
  loop_r <- loop_r[order]

  theta <- seq(0, 2 * pi, length.out = n + 1)[-1]
  vertex_cell <- rep(loop_cell, each = n)
  vertex_r <- rep(loop_r, each = n)
  data.frame(
    cell = vertex_cell,
    loop = rep(seq_along(loop_cell), each = n),
    x = x[vertex_cell] + vertex_r * rx[vertex_cell] * cos(theta),
    y = y[vertex_cell] + vertex_r * ry[vertex_cell] * sin(theta)
  )
}

# Squares given as a centre offset and a half-side per loop.
square_loops <- function(loop_cell, loop_dx, loop_dy, loop_half, x, y, rx, ry) {
  rx <- rep_len(rx, length(x))
  ry <- rep_len(ry, length(x))
  order <- order(loop_cell)
  loop_cell <- loop_cell[order]

  vertex_cell <- rep(loop_cell, each = 4)
  dx <- rep(loop_dx[order], each = 4) +
    rep(loop_half[order], each = 4) * c(-1, 1, 1, -1)
  dy <- rep(loop_dy[order], each = 4) +
    rep(loop_half[order], each = 4) * c(-1, -1, 1, 1)
  data.frame(
    cell = vertex_cell,
    loop = rep(seq_along(loop_cell), each = 4),
    x = x[vertex_cell] + dx * rx[vertex_cell],
    y = y[vertex_cell] + dy * ry[vertex_cell]
  )
}

# The lattice spacing along x and along y: the smallest gap between distinct
# values. An axis with a single value takes the spacing of the other.
lattice_pitch <- function(x, y) {
  gap <- function(v) {
    gaps <- diff(sort(unique(v)))
    gaps <- gaps[gaps > 0]
    if (length(gaps) == 0) NA_real_ else min(gaps)
  }
  pitch <- c(gap(x), gap(y))
  if (all(is.na(pitch))) {
    return(c(1, 1))
  }
  pitch[is.na(pitch)] <- pitch[!is.na(pitch)]
  pitch
}

check_levels <- function(level, steps, call = rlang::caller_env()) {
  if (!is.numeric(level)) {
    cli::cli_abort(
      c(
        "The {.field level} aesthetic must be numeric, not {.obj_type_friendly {level}}.",
        i = "Add {.fn scale_level_discrete} to map a factor to levels."
      ),
      call = call
    )
  }
  bad <- level != round(level) | level < 1 | level > length(steps)
  if (any(bad)) {
    cli::cli_abort(
      c(
        "The {.field level} aesthetic must be a whole number from 1 to {length(steps)}.",
        x = "{sum(bad)} value{?s} {?is/are} outside that range.",
        i = "Add {.fn scale_level_binned} to class a continuous variable."
      ),
      call = call
    )
  }
  invisible(level)
}

shift <- function(data, column, by) {
  data[[column]] <- data[[column]] + by
  data
}
