# Font sets for Urban Atlas plates

`urban_fonts()` returns the font families of a named set: one for the
bold capitals of legends and titles, and one for secondary text. The
package does not include the fonts. You must install them on the system.
If the package cannot find a family, it uses the default sans-serif and
gives a warning.

## Usage

``` r
urban_fonts(fonts = c("manifold", "broadway", "subway", "narroway"))
```

## Arguments

- fonts:

  One of `"manifold"`, `"broadway"`, `"subway"`, or `"narroway"`.

## Value

A list with elements `caps` and `text`, each a font family name.

## Font sets

- `"manifold"`, the default: Manifold Extended CF capitals, close to the
  extended grotesque of the original plates, with Manifold CF text. The
  package registers these as the families `"Urban Caps"` and
  `"Urban Text"`, because requesting the bold face of so large a family
  by name is unreliable.

- `"broadway"`: Broadway capitals with Subway text.

- `"subway"`: Subway throughout.

- `"narroway"`: Narroway throughout.

## See also

[`theme_urban()`](https://kjhealy.github.io/nycggurban/reference/theme_urban.md),
which uses a font set.

## Examples

``` r
urban_fonts("manifold")
#> $caps
#> [1] ""
#> 
#> $text
#> [1] ""
#> 
```
