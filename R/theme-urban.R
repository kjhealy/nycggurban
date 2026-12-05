#' Urban Atlas plate theme
#'
#' A theme for map plates in the manner of the *Urban Atlas*: off-white paper,
#' a thin neatline around the panel, no axes, and the legend as a single strip
#' of bold capitals in the ink of the mapped variable, above the panel on the
#' left. Titles and captions are set in the tan of the base map.
#'
#' The theme also sets the default ink and paper of ordinary geoms through
#' [ggplot2::element_geom()], so that line work such as `geom_sf()` is drawn
#' in the base-map tan unless a colour is given.
#'
#' @param base_size Base font size in points. Legend text, titles, and
#'   captions are all set at this size, as on the original plates.
#' @param fonts The font set, passed to [urban_fonts()]: one of `"manifold"`,
#'   `"broadway"`, `"subway"`, or `"narroway"`.
#' @param ink The ink of the legend text: a role from [urban_inks()], such as
#'   `"density"` or `"income"`, or any colour.
#' @param palette The ink palette, passed to [urban_inks()].
#' @param axes If `TRUE`, draw axis labels and titles in the base-map tan, for
#'   charts. The default, `FALSE`, suits maps.
#' @param caps_family,text_family Font families that override those chosen by
#'   `fonts`.
#'
#' @section Graphics devices:
#' The package registers the font sets through systemfonts. Draw plots that
#' use this theme on a device that supports systemfonts, such as those of the
#' ragg or svglite packages. The base `pdf()` device cannot use these fonts.
#' Use `cairo_pdf()` for PDF output.
#'
#' @return A ggplot2 theme.
#' @export
#' @examplesIf interactive() || identical(Sys.getenv("IN_PKGDOWN"), "true")
#' # The fonts need a graphics device that uses systemfonts, such as ragg.
#' library(ggplot2)
#'
#' cells <- expand.grid(x = 1:8, y = 1:6)
#' cells$people <- 4000 * exp(-((cells$x - 3)^2 + (cells$y - 3)^2) / 6)
#'
#' ggplot(cells, aes(x, y, level = people)) +
#'   geom_urban_disc() +
#'   scale_level_binned(
#'     name = "RESIDENTIAL POPULATION DENSITY",
#'     breaks = c(50, 200, 500, 1200, 3600)
#'   ) +
#'   coord_equal() +
#'   labs(caption = "NEW YORK WEST") +
#'   theme_urban()
theme_urban <- function(
  base_size = 11,
  fonts = "manifold",
  ink = "density",
  palette = NULL,
  axes = FALSE,
  caps_family = NULL,
  text_family = NULL
) {
  inks <- urban_inks(palette)
  families <- urban_fonts(fonts)
  caps_family <- caps_family %||% families$caps
  text_family <- text_family %||% families$text
  legend_ink <- if (ink %in% names(inks)) inks[[ink]] else ink

  caps <- function(colour, ...) {
    ggplot2::element_text(
      family = caps_family,
      face = "bold",
      size = base_size,
      colour = colour,
      ...
    )
  }
  half <- base_size / 2

  plate <- ggplot2::theme_void(
    base_size = base_size,
    base_family = text_family
  ) +
    ggplot2::theme(
      plot.background = ggplot2::element_rect(
        fill = inks[["paper"]],
        colour = NA
      ),
      panel.border = ggplot2::element_rect(
        fill = NA,
        colour = inks[["base"]],
        linewidth = 0.4
      ),
      plot.margin = ggplot2::margin(base_size, base_size, base_size, base_size),

      legend.position = "top",
      legend.justification = "left",
      legend.direction = "horizontal",
      legend.title.position = "left",
      legend.title = caps(legend_ink, margin = ggplot2::margin(r = base_size)),
      legend.text = caps(legend_ink, margin = ggplot2::margin(l = half / 2)),
      legend.key.size = grid::unit(base_size * 1.15, "pt"),
      legend.key.spacing.x = grid::unit(base_size, "pt"),
      legend.margin = ggplot2::margin(0, 0, 0, 0),
      legend.box.spacing = grid::unit(half, "pt"),

      plot.title = caps(
        inks[["base"]],
        hjust = 0,
        margin = ggplot2::margin(b = half)
      ),
      plot.subtitle = ggplot2::element_text(
        colour = inks[["base"]],
        hjust = 0,
        margin = ggplot2::margin(b = half)
      ),
      plot.caption = caps(
        inks[["base"]],
        hjust = 0,
        margin = ggplot2::margin(t = half)
      ),
      plot.title.position = "panel",
      plot.caption.position = "panel",

      geom = ggplot2::element_geom(
        ink = inks[["base"]],
        paper = inks[["paper"]],
        family = text_family
      )
    )

  if (!axes) {
    return(plate)
  }
  plate +
    ggplot2::theme(
      axis.text = ggplot2::element_text(
        colour = inks[["base"]],
        size = base_size * 0.8,
        margin = ggplot2::margin(half / 2, half / 2, half / 2, half / 2)
      ),
      axis.title = caps(inks[["base"]]),
      axis.title.x = caps(inks[["base"]], margin = ggplot2::margin(t = half)),
      axis.title.y = caps(
        inks[["base"]],
        angle = 90,
        margin = ggplot2::margin(r = half)
      )
    )
}
