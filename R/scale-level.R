#' Scales for symbol levels
#'
#' `scale_level_binned()` classes a continuous variable into the whole-number
#' levels drawn by [geom_urban_disc()]. `scale_level_discrete()` does the same
#' for a factor, in the order of its levels.
#'
#' By default `scale_level_binned()` follows the *Urban Atlas* convention that
#' a cell below the lowest class has no symbol: values under the first break
#' are censored, and the layer drops them.
#'
#' @section Two variables on one plate:
#' A plot has one scale for each aesthetic, so two layers that class
#' different variables, such as density discs under income rings, need a
#' second `level` scale. Add `ggnewscale::new_scale("level")` between the
#' two layers, and give each layer its own `scale_level_binned()`.
#'
#' @param name The legend title.
#' @param breaks For `scale_level_binned()`, the class boundaries. Values
#'   above the last break form the highest level.
#' @param limits The range of the scale. The default for
#'   `scale_level_binned()`, `NULL`, starts the scale at the first break when
#'   `breaks` is numeric.
#' @param oob What to do with values outside `limits`. The default censors
#'   them.
#' @param guide The legend type. The default for `scale_level_binned()` is
#'   [guide_urban()], which shows one key and one range label for each class.
#' @param ... Other arguments passed on to [ggplot2::binned_scale()] or
#'   [ggplot2::discrete_scale()].
#'
#' @return A ggplot2 scale.
#' @export
#' @examples
#' library(ggplot2)
#'
#' cells <- expand.grid(x = 1:8, y = 1:6)
#' cells$people <- 4000 * exp(-((cells$x - 3)^2 + (cells$y - 3)^2) / 6)
#'
#' ggplot(cells, aes(x, y, level = people)) +
#'   geom_urban_disc() +
#'   scale_level_binned(
#'     name = "Residential population density",
#'     breaks = c(50, 200, 500, 1200, 3600)
#'   ) +
#'   coord_equal()
scale_level_binned <- function(
  name = ggplot2::waiver(),
  ...,
  breaks = ggplot2::waiver(),
  limits = NULL,
  oob = scales::oob_censor,
  guide = guide_urban()
) {
  if (is.null(limits) && is.numeric(breaks)) {
    limits <- c(min(breaks), NA)
  }
  ggplot2::binned_scale(
    aesthetics = "level",
    name = name,
    palette = seq_along,
    breaks = breaks,
    limits = limits,
    oob = oob,
    guide = guide,
    ...
  )
}

#' @rdname scale_level_binned
#' @export
scale_level_discrete <- function(
  name = ggplot2::waiver(),
  ...,
  guide = "legend"
) {
  ggplot2::discrete_scale(
    aesthetics = "level",
    name = name,
    palette = seq_len,
    guide = guide,
    ...
  )
}
