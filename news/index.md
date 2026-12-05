# Changelog

## nycggurban (development version)

- `overprint = TRUE` now multiplies a layer’s ink with the layers
  beneath it. It did not do so before: an overprinted layer simply
  covered those beneath. The layers are composed by
  [`coord_urban()`](https://kjhealy.github.io/nycggurban/reference/urban_panel.md),
  so the plot must use it, and
  [`coord_urban()`](https://kjhealy.github.io/nycggurban/reference/urban_panel.md)
  with no panel is a Cartesian coordinate system for charts.
- The `"manifold"` font set now uses the Manifold CF families by their
  own names, so the fonts also appear in PDFs made with
  [`cairo_pdf()`](https://rdrr.io/r/grDevices/cairo.html).
- The symbol geoms now work on charts as well as maps: each symbol is
  the largest that fits its cell, `pitch` may differ along `x` and `y`,
  and
  [`theme_urban()`](https://kjhealy.github.io/nycggurban/reference/theme_urban.md)
  gains an `axes` argument.
- New
  [`geom_urban_rings()`](https://kjhealy.github.io/nycggurban/reference/geom_urban_rings.md)
  draws the concentric-ring symbols of the personal income plates, and
  [`geom_urban_square()`](https://kjhealy.github.io/nycggurban/reference/geom_urban_square.md)
  the square land-use symbols, with
  [`scale_style_discrete()`](https://kjhealy.github.io/nycggurban/reference/scale_style_discrete.md),
  [`scale_style_manual()`](https://kjhealy.github.io/nycggurban/reference/scale_style_discrete.md),
  and
  [`scale_style_identity()`](https://kjhealy.github.io/nycggurban/reference/scale_style_discrete.md)
  to choose the style of each category.
- The symbol geoms gain an `overprint` argument, which prints a layer
  over those beneath it as a second ink, so that overlapping inks
  darken.
- New
  [`urban_panel()`](https://kjhealy.github.io/nycggurban/reference/urban_panel.md),
  [`coord_urban()`](https://kjhealy.github.io/nycggurban/reference/urban_panel.md),
  and
  [`urban_panel_size()`](https://kjhealy.github.io/nycggurban/reference/urban_panel.md)
  set up square panels of 80 by 80 cells and the size at which they are
  at 1:48,000.
- New
  [`theme_urban()`](https://kjhealy.github.io/nycggurban/reference/theme_urban.md)
  is a plate theme: paper background, neatline, and the legend as a
  strip of bold capitals in the ink of the mapped variable.
  [`urban_fonts()`](https://kjhealy.github.io/nycggurban/reference/urban_fonts.md)
  selects the Manifold, Broadway, Subway, or Narroway fonts.
- New
  [`guide_urban()`](https://kjhealy.github.io/nycggurban/reference/guide_urban.md),
  the default legend of
  [`scale_level_binned()`](https://kjhealy.github.io/nycggurban/reference/scale_level_binned.md),
  shows each symbol with the range of its class, labelled by
  [`label_urban_range()`](https://kjhealy.github.io/nycggurban/reference/guide_urban.md).
- New
  [`layer_urban_base()`](https://kjhealy.github.io/nycggurban/reference/layer_urban_base.md)
  draws a New York City base map of shoreline and land-based streets in
  one ink, with a `strength` argument.
- New
  [`urban_grid()`](https://kjhealy.github.io/nycggurban/reference/urban_grid.md)
  builds a square lattice of cells (250 m by default), and
  [`urban_aggregate()`](https://kjhealy.github.io/nycggurban/reference/urban_aggregate.md)
  moves polygon data such as census blocks onto it, by area or by
  centroid.
- New
  [`urban_inks()`](https://kjhealy.github.io/nycggurban/reference/urban_inks.md)
  returns one of three ink palettes: `"brick"` (the default, legible
  under colour-vision deficiency), `"atlas"` (the original 1966 inks),
  and `"harvest"` (earth tones).
  [`scale_colour_urban()`](https://kjhealy.github.io/nycggurban/reference/urban_inks.md)
  and
  [`scale_fill_urban()`](https://kjhealy.github.io/nycggurban/reference/urban_inks.md)
  apply them to discrete variables.
- New
  [`geom_urban_disc()`](https://kjhealy.github.io/nycggurban/reference/geom_urban_disc.md)
  draws the graded disc symbols of the *Urban Atlas* density plates on a
  regular lattice, with symbol sizes in data units.
- New
  [`scale_level_binned()`](https://kjhealy.github.io/nycggurban/reference/scale_level_binned.md)
  and
  [`scale_level_discrete()`](https://kjhealy.github.io/nycggurban/reference/scale_level_binned.md)
  map a variable to symbol levels, and the legend shows the symbols
  themselves.
