# Scales for square styles

These scales map the categories of a variable to the styles drawn by
[`geom_urban_square()`](https://kjhealy.github.io/nycggurban/reference/geom_urban_square.md).
`scale_style_discrete()` is the default, and uses the styles in a fixed
order: `"outline"`, `"frame"`, `"fill"`, `"hollow"`, `"quarter"`.
`scale_style_manual()` gives the style of each category explicitly, and
`scale_style_identity()` uses a column that already holds style names.

## Usage

``` r
scale_style_discrete(name = ggplot2::waiver(), ..., guide = "legend")

scale_style_manual(name = ggplot2::waiver(), ..., values, guide = "legend")

scale_style_identity(name = ggplot2::waiver(), ..., guide = "none")
```

## Arguments

- name:

  The legend title.

- ...:

  Other arguments passed on to
  [`ggplot2::discrete_scale()`](https://ggplot2.tidyverse.org/reference/discrete_scale.html),
  [`ggplot2::scale_discrete_manual()`](https://ggplot2.tidyverse.org/reference/scale_manual.html),
  or
  [`ggplot2::scale_discrete_identity()`](https://ggplot2.tidyverse.org/reference/scale_identity.html).

- guide:

  The legend type.

- values:

  For `scale_style_manual()`, a character vector of styles, named by
  category.

## Value

A ggplot2 scale.

## Examples

``` r
library(ggplot2)

cells <- data.frame(x = 1:5, y = 1, use = letters[1:5])
ggplot(cells, aes(x, y, style = use)) +
  geom_urban_square() +
  coord_equal()
```
