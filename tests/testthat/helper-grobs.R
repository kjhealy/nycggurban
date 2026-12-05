# The symbol geoms return a grob that builds its path when drawn. This draws
# it in a viewport of known size, on a null device, and returns the path.
symbol_path <- function(grob, width = 4, height = 4) {
  grDevices::pdf(NULL, width = width, height = height)
  withr::defer(grDevices::dev.off())
  grid::pushViewport(grid::viewport())
  if (inherits(grob, "GridGroup")) {
    grob <- grob$src
  }
  grid::makeContent(grob)$children[[1]]
}
