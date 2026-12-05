# nycggurban (development version)

* The symbol geoms now work on charts as well as maps: each symbol is the
  largest that fits its cell, `pitch` may differ along `x` and `y`, and
  `theme_urban()` gains an `axes` argument.
* New `geom_urban_rings()` draws the concentric-ring symbols of the personal
  income plates, and `geom_urban_square()` the square land-use symbols, with
  `scale_style_discrete()`, `scale_style_manual()`, and
  `scale_style_identity()` to choose the style of each category.
* The symbol geoms gain an `overprint` argument, which prints a layer over
  those beneath it as a second ink, so that overlapping inks darken.
* New `urban_panel()`, `coord_urban()`, and `urban_panel_size()` set up square
  panels of 80 by 80 cells and the size at which they are at 1:48,000.
* New `theme_urban()` is a plate theme: paper background, neatline, and the
  legend as a strip of bold capitals in the ink of the mapped variable.
  `urban_fonts()` selects the Manifold, Broadway, Subway, or Narroway fonts.
* New `guide_urban()`, the default legend of `scale_level_binned()`, shows
  each symbol with the range of its class, labelled by `label_urban_range()`.
* New `layer_urban_base()` draws a New York City base map of shoreline and
  land-based streets in one ink, with a `strength` argument.
* New `urban_grid()` builds a square lattice of cells (250 m by default), and
  `urban_aggregate()` moves polygon data such as census blocks onto it, by
  area or by centroid.
* New `urban_inks()` returns one of three ink palettes: `"brick"` (the
  default, legible under colour-vision deficiency), `"atlas"` (the original
  1966 inks), and `"harvest"` (earth tones). `scale_colour_urban()` and
  `scale_fill_urban()` apply them to discrete variables.
* New `geom_urban_disc()` draws the graded disc symbols of the *Urban Atlas*
  density plates on a regular lattice, with symbol sizes in data units.
* New `scale_level_binned()` and `scale_level_discrete()` map a variable to
  symbol levels, and the legend shows the symbols themselves.
