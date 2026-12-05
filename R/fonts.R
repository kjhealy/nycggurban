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
#'   extended grotesque of the original plates, with Manifold CF text.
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
  lapply(font_sets[[fonts]], available_family)
}

font_sets <- list(
  manifold = list(caps = "Manifold Extended CF", text = "Manifold CF"),
  broadway = list(caps = "Broadway", text = "Subway"),
  subway = list(caps = "Subway", text = "Subway"),
  narroway = list(caps = "Narroway", text = "Narroway")
)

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
