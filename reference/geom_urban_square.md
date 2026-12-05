# Square land-use symbols on a regular lattice

Draws the land-use symbols of the *Urban Atlas*: a square in each
lattice cell, whose style tells one category of land from another. The
squares share the lattice of
[`geom_urban_disc()`](https://kjhealy.github.io/nycggurban/reference/geom_urban_disc.md)
and are designed to be printed with it.

## Usage

``` r
geom_urban_square(
  mapping = NULL,
  data = NULL,
  stat = "identity",
  position = "identity",
  ...,
  pitch = NULL,
  side = 0.91,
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

- side:

  The side of the square, as a fraction of the pitch.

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

  If `TRUE`, the default, cells with a missing `style` are dropped
  silently.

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

## Styles

The `style` aesthetic takes one of five names. The plate of 1966 used
them as follows.

- `"outline"`: a thin outline. Industrial land in the built ink, and
  airports and cemeteries in the open ink.

- `"frame"`: a heavy outline. Commercial land.

- `"fill"`: a solid square. Parks.

- `"hollow"`: a solid square with a small open centre. Large
  institutions.

- `"quarter"`: a thin outline with one quarter filled. Institutions.

## Aesthetics

`geom_urban_square()` understands the following aesthetics. Required
aesthetics are in bold.

- **`x`**, **`y`**: the cell centre.

- `style`: the style of the square.
  [`scale_style_discrete()`](https://kjhealy.github.io/nycggurban/reference/scale_style_discrete.md)
  maps a factor to styles. Give the styles of each category with
  [`scale_style_manual()`](https://kjhealy.github.io/nycggurban/reference/scale_style_discrete.md).
  The default is `"outline"`.

- `colour`: the ink. The default is the built ink of the `"brick"`
  palette. See
  [`urban_inks()`](https://kjhealy.github.io/nycggurban/reference/urban_inks.md).

- `alpha`

## See also

[`scale_style_manual()`](https://kjhealy.github.io/nycggurban/reference/scale_style_discrete.md)
to assign styles to categories.

## Examples

``` r
library(ggplot2)

cells <- expand.grid(x = 1:5, y = 1:3)
cells$use <- rep(c("Industrial", "Commercial", "Park"), 5)

ggplot(cells, aes(x, y, style = use, colour = use)) +
  geom_urban_square() +
  scale_style_manual(
    values = c(Industrial = "outline", Commercial = "frame", Park = "fill")
  ) +
  scale_colour_manual(
    values = c(
      Industrial = urban_inks()[["built"]],
      Commercial = urban_inks()[["built"]],
      Park = urban_inks()[["open"]]
    )
  ) +
  coord_equal()
```
