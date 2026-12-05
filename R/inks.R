#' Urban Atlas ink palettes
#'
#' `urban_inks()` returns the spot-colour inks of a palette, named by the role
#' each ink plays on a plate. `scale_colour_urban()` and `scale_fill_urban()`
#' use the four data inks, in that order, for a discrete variable.
#'
#' @section Palettes:
#' - `"brick"`, the default, stays close to the 1966 inks but remains legible
#'   under red-green colour-vision deficiency: a brick red, a lighter blue, a
#'   dark plum, and the original leaf green.
#' - `"atlas"` is the original ink set, sampled from scans of the *Urban
#'   Atlas*. Its blue and purple are hard to tell apart under red-green
#'   colour-vision deficiency.
#' - `"harvest"` is an earth-tone alternative that also remains legible under
#'   colour-vision deficiency: burnt orange, navy, umber, and teal.
#'
#' All three share the tan base-map ink and the off-white paper.
#'
#' @section Roles:
#' - `density`: residential population density.
#' - `income`: personal income.
#' - `built`: industrial and commercial land.
#' - `open`: parks, institutions, airports, and cemeteries.
#' - `base`: base-map line work, neatlines, and panel titles.
#' - `paper`: the background.
#'
#' @param palette One of `"brick"`, `"atlas"`, or `"harvest"`. The default is
#'   the `nycggurban.palette` option, or `"brick"` if that is unset.
#' @param ... Other arguments passed on to [ggplot2::discrete_scale()].
#' @param aesthetics The aesthetics the scale applies to.
#'
#' @return `urban_inks()` returns a named character vector of hex colours.
#'   The scale functions return a ggplot2 scale.
#' @export
#' @examples
#' urban_inks()
#' urban_inks("atlas")[["density"]]
#'
#' library(ggplot2)
#' ggplot(mpg, aes(displ, hwy, colour = drv)) +
#'   geom_point() +
#'   scale_colour_urban()
urban_inks <- function(palette = NULL) {
  palette <- palette %||% getOption("nycggurban.palette", "brick")
  palette <- rlang::arg_match0(palette, names(ink_palettes), "palette")
  c(ink_palettes[[palette]], ink_ground)
}

#' @rdname urban_inks
#' @export
scale_colour_urban <- function(..., palette = NULL, aesthetics = "colour") {
  ggplot2::discrete_scale(
    aesthetics = aesthetics,
    palette = data_ink_palette(palette),
    ...
  )
}

#' @rdname urban_inks
#' @export
scale_color_urban <- scale_colour_urban

#' @rdname urban_inks
#' @export
scale_fill_urban <- function(..., palette = NULL, aesthetics = "fill") {
  ggplot2::discrete_scale(
    aesthetics = aesthetics,
    palette = data_ink_palette(palette),
    ...
  )
}

data_ink_palette <- function(palette) {
  inks <- urban_inks(palette)[names(ink_palettes[[1]])]
  function(n) {
    if (n > length(inks)) {
      cli::cli_abort(c(
        "An ink palette has {length(inks)} data inks, but {n} are needed.",
        i = "Reduce the number of categories, or set colours by hand."
      ))
    }
    unname(inks[seq_len(n)])
  }
}

ink_palettes <- list(
  brick = c(
    density = "#B8401F",
    income = "#1F6FA8",
    built = "#4A3548",
    open = "#98CE59"
  ),
  atlas = c(
    density = "#BF2444",
    income = "#03538D",
    built = "#54366A",
    open = "#98CE59"
  ),
  harvest = c(
    density = "#D55E00",
    income = "#12527F",
    built = "#5B3A29",
    open = "#2A9D8F"
  )
)

ink_ground <- c(base = "#C3B0A0", paper = "#FDF5EF")
