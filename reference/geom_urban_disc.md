# Graded disc symbols on a regular lattice

Draws the residential population density symbol of the *Urban Atlas*: a
ring of fixed diameter in every lattice cell, with a centred disc whose
size steps up with the class of the cell. The highest class is a solid
disc. Symbol sizes are in data units, so the symbols fill their cells at
any output size.

## Usage

``` r
geom_urban_disc(
  mapping = NULL,
  data = NULL,
  stat = "identity",
  position = "identity",
  ...,
  pitch = NULL,
  steps = c(0.05, 0.31, 0.5, 0.63, 0.93),
  ring = 0.88,
  stroke = 0.09,
  overprint = FALSE,
  na.rm = TRUE,
  show.legend = NA,
  inherit.aes = TRUE
)
```

## Arguments

- mapping:

  Set of aesthetic mappings created by
  [`aes()`](https://ggplot2.tidyverse.org/reference/aes.html). If
  specified and `inherit.aes = TRUE` (the default), it is combined with
  the default mapping at the top level of the plot. You must supply
  `mapping` if there is no plot mapping.

- data:

  The data to be displayed in this layer. There are three options:

  If `NULL`, the default, the data is inherited from the plot data as
  specified in the call to
  [`ggplot()`](https://ggplot2.tidyverse.org/reference/ggplot.html).

  A `data.frame`, or other object, will override the plot data. All
  objects will be fortified to produce a data frame. See
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  for which variables will be created.

  A `function` will be called with a single argument, the plot data. The
  return value must be a `data.frame`, and will be used as the layer
  data. A `function` can be created from a `formula` (e.g.
  `~ head(.x, 10)`).

- stat:

  The statistical transformation to use on the data for this layer. When
  using a `geom_*()` function to construct a layer, the `stat` argument
  can be used to override the default coupling between geoms and stats.
  The `stat` argument accepts the following:

  - A `Stat` ggproto subclass, for example `StatCount`.

  - A string naming the stat. To give the stat as a string, strip the
    function name of the `stat_` prefix. For example, to use
    [`stat_count()`](https://ggplot2.tidyverse.org/reference/geom_bar.html),
    give the stat as `"count"`.

  - For more information and other ways to specify the stat, see the
    [layer
    stat](https://ggplot2.tidyverse.org/reference/layer_stats.html)
    documentation.

- position:

  A position adjustment to use on the data for this layer. This can be
  used in various ways, including to prevent overplotting and improving
  the display. The `position` argument accepts the following:

  - The result of calling a position function, such as
    [`position_jitter()`](https://ggplot2.tidyverse.org/reference/position_jitter.html).
    This method allows for passing extra arguments to the position.

  - A string naming the position adjustment. To give the position as a
    string, strip the function name of the `position_` prefix. For
    example, to use
    [`position_jitter()`](https://ggplot2.tidyverse.org/reference/position_jitter.html),
    give the position as `"jitter"`.

  - For more information and other ways to specify the position, see the
    [layer
    position](https://ggplot2.tidyverse.org/reference/layer_positions.html)
    documentation.

- ...:

  Other arguments passed on to
  [`layer()`](https://ggplot2.tidyverse.org/reference/layer.html)'s
  `params` argument. These arguments broadly fall into one of 4
  categories below. Notably, further arguments to the `position`
  argument, or aesthetics that are required can *not* be passed through
  `...`. Unknown arguments that are not part of the 4 categories below
  are ignored.

  - Static aesthetics that are not mapped to a scale, but are at a fixed
    value and apply to the layer as a whole. For example,
    `colour = "red"` or `linewidth = 3`. The geom's documentation has an
    **Aesthetics** section that lists the available options. The
    'required' aesthetics cannot be passed on to the `params`. Please
    note that while passing unmapped aesthetics as vectors is
    technically possible, the order and required length is not
    guaranteed to be parallel to the input data.

  - When constructing a layer using a `stat_*()` function, the `...`
    argument can be used to pass on parameters to the `geom` part of the
    layer. An example of this is
    `stat_density(geom = "area", outline.type = "both")`. The geom's
    documentation lists which parameters it can accept.

  - Inversely, when constructing a layer using a `geom_*()` function,
    the `...` argument can be used to pass on parameters to the `stat`
    part of the layer. An example of this is
    `geom_area(stat = "density", adjust = 0.5)`. The stat's
    documentation lists which parameters it can accept.

  - The `key_glyph` argument of
    [`layer()`](https://ggplot2.tidyverse.org/reference/layer.html) may
    also be passed on through `...`. This can be one of the functions
    described as [key
    glyphs](https://ggplot2.tidyverse.org/reference/draw_key.html), to
    change the display of the layer in the legend.

- pitch:

  The distance between neighbouring cell centres, in data units: one
  number, or two for a lattice spaced differently along `x` and `y`. The
  default, `NULL`, uses the smallest gap between distinct values on each
  axis.

- steps:

  Disc radius for each level, as a fraction of half the pitch. A step
  that reaches the ring is drawn as a solid disc.

- ring, stroke:

  Radius and line width of the ring, as fractions of half the pitch.

- overprint:

  If `TRUE`, the layer is printed over what lies beneath it as a second
  ink would be: overlapping inks darken (the multiply blend mode). Two
  saturated inks multiply to a colour close to black. For a different
  mix, give the name of another blend mode: `"darken"`, `"overlay"`,
  `"soft.light"`, `"hard.light"`, `"color.burn"`, `"exclusion"`, or
  `"difference"`. The plot must use
  [`coord_urban()`](https://kjhealy.github.io/nycggurban/reference/urban_panel.md),
  which composes the layers. The graphics device must support
  compositing, as those of the ragg package and
  [`cairo_pdf()`](https://rdrr.io/r/grDevices/cairo.html) do.

- na.rm:

  If `TRUE`, the default, cells with a missing `level` are dropped
  silently. A cell below the lowest class has no symbol in the *Urban
  Atlas*, so missing levels are expected.

- show.legend:

  logical. Should this layer be included in the legends? `NA`, the
  default, includes if any aesthetics are mapped. `FALSE` never
  includes, and `TRUE` always includes. It can also be a named logical
  vector to finely select the aesthetics to display. To include legend
  keys for all levels, even when no data exists, use `TRUE`. If `NA`,
  all levels are shown in legend, but unobserved levels are omitted.

- inherit.aes:

  If `FALSE`, overrides the default aesthetics, rather than combining
  with them. This is most useful for helper functions that define both
  data and aesthetics and shouldn't inherit behaviour from the default
  plot specification, e.g.
  [`annotation_borders()`](https://ggplot2.tidyverse.org/reference/annotation_borders.html).

## Value

A ggplot2 layer.

## Details

The symbols also work away from maps, as a graded alternative to a heat
map: on any lattice of `x` and `y` values, including discrete ones, each
symbol is the largest that fits its cell. Use `stat = "sum"` to count
observations in the cells of two discrete variables, or
`stat = "bin_2d"` to bin two continuous ones.

## Aesthetics

`geom_urban_disc()` understands the following aesthetics. Required
aesthetics are in bold.

- **`x`**, **`y`**: the cell centre.

- **`level`**: the class of the cell, a whole number from 1 to
  `length(steps)`. Map a continuous variable with
  [`scale_level_binned()`](https://kjhealy.github.io/nycggurban/reference/scale_level_binned.md)
  or a factor with
  [`scale_level_discrete()`](https://kjhealy.github.io/nycggurban/reference/scale_level_binned.md).

- `colour`: the ink. The default is the density ink of the `"brick"`
  palette. See
  [`urban_inks()`](https://kjhealy.github.io/nycggurban/reference/urban_inks.md).

- `alpha`

## See also

[`scale_level_binned()`](https://kjhealy.github.io/nycggurban/reference/scale_level_binned.md)
to class a continuous variable.
[`geom_urban_rings()`](https://kjhealy.github.io/nycggurban/reference/geom_urban_rings.md)
and
[`geom_urban_square()`](https://kjhealy.github.io/nycggurban/reference/geom_urban_square.md)
for the other symbols.

## Examples

``` r
library(ggplot2)

cells <- expand.grid(x = 1:8, y = 1:6)
cells$people <- 4000 * exp(-((cells$x - 3)^2 + (cells$y - 3)^2) / 6)

ggplot(cells, aes(x, y, level = people)) +
  geom_urban_disc() +
  scale_level_binned(breaks = c(50, 200, 500, 1200, 3600)) +
  coord_equal()


# Counts for two discrete variables
ggplot(diamonds, aes(cut, clarity)) +
  geom_urban_disc(aes(level = after_stat(n)), stat = "sum") +
  scale_level_binned(breaks = c(1, 500, 1500, 3000, 4500))
```
