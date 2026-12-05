#' Font sets for Urban Atlas plates
#'
#' `urban_fonts()` returns the font families of a named set: one for the bold
#' capitals of legends and titles, and one for secondary text. The package
#' does not include the fonts. You must install them on the system. If the
#' package cannot find a family, it uses the default sans-serif and gives a
#' warning.
#'
#' @section Font sets:
#' - `"manifold"`, the default: Manifold Extended CF capitals, close to the
#'   extended grotesque of the original plates, with Manifold CF text. The
#'   package registers these as the families `"Urban Caps"` and
#'   `"Urban Text"`, because requesting the bold face of so large a family by
#'   name is unreliable.
#' - `"broadway"`: Broadway capitals with Subway text.
#' - `"subway"`: Subway throughout.
#' - `"narroway"`: Narroway throughout.
#'
#' @param fonts One of `"manifold"`, `"broadway"`, `"subway"`, or
#'   `"narroway"`.
#'
#' @return A list with elements `caps` and `text`, each a font family name.
#' @seealso [theme_urban()], which uses a font set.
#' @export
#' @examples
#' urban_fonts("manifold")
urban_fonts <- function(
  fonts = c("manifold", "broadway", "subway", "narroway")
) {
  fonts <- rlang::arg_match(fonts)
  if (fonts == "manifold") {
    register_manifold()
  }
  families <- font_sets[[fonts]]
  lapply(families, available_family)
}

font_sets <- list(
  manifold = list(caps = "Urban Caps", text = "Urban Text"),
  broadway = list(caps = "Broadway", text = "Subway"),
  subway = list(caps = "Subway", text = "Subway"),
  narroway = list(caps = "Narroway", text = "Narroway")
)

manifold_faces <- list(
  "Urban Caps" = list(
    family = "Manifold Extended CF",
    styles = c("Demi Bold", "Bold", "Demi Bold Oblique", "Bold Oblique")
  ),
  "Urban Text" = list(
    family = "Manifold CF",
    styles = c("Regular", "Bold", "Regular Oblique", "Bold Oblique")
  )
)

# Register the Manifold faces under the package's own family names, if the
# fonts are installed and not yet registered.
register_manifold <- function() {
  installed <- systemfonts::system_fonts()
  registered <- systemfonts::registry_fonts()$family
  for (name in setdiff(names(manifold_faces), registered)) {
    spec <- manifold_faces[[name]]
    faces <- installed[installed$family == spec$family, ]
    paths <- faces$path[match(spec$styles, faces$style)]
    if (anyNA(paths)) {
      next
    }
    systemfonts::register_font(
      name,
      plain = paths[[1]],
      bold = paths[[2]],
      italic = paths[[3]],
      bolditalic = paths[[4]]
    )
  }
  invisible(NULL)
}

available_family <- function(family) {
  known <- c(
    systemfonts::system_fonts()$family,
    systemfonts::registry_fonts()$family
  )
  if (family %in% known) {
    return(family)
  }
  cli::cli_warn(
    c(
      "Can't find the font family {.val {family}}.",
      i = "Using the default sans-serif instead."
    ),
    .frequency = "once",
    .frequency_id = paste0("nycggurban_font_", family)
  )
  ""
}
