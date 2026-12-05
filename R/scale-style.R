#' Scales for square styles
#'
#' These scales map the categories of a variable to the styles drawn by
#' [geom_urban_square()]. `scale_style_discrete()` is the default, and uses
#' the styles in a fixed order: `"outline"`, `"frame"`, `"fill"`, `"hollow"`,
#' `"quarter"`. `scale_style_manual()` gives the style of each category
#' explicitly, and `scale_style_identity()` uses a column that already holds
#' style names.
#'
#' @param name The legend title.
#' @param values For `scale_style_manual()`, a character vector of styles,
#'   named by category.
#' @param guide The legend type.
#' @param ... Other arguments passed on to [ggplot2::discrete_scale()],
#'   [ggplot2::scale_discrete_manual()], or
#'   [ggplot2::scale_discrete_identity()].
#'
#' @return A ggplot2 scale.
#' @export
#' @examples
#' library(ggplot2)
#'
#' cells <- data.frame(x = 1:5, y = 1, use = letters[1:5])
#' ggplot(cells, aes(x, y, style = use)) +
#'   geom_urban_square() +
#'   coord_equal()
scale_style_discrete <- function(
  name = ggplot2::waiver(),
  ...,
  guide = "legend"
) {
  styles <- names(square_styles())
  ggplot2::discrete_scale(
    aesthetics = "style",
    name = name,
    palette = function(n) {
      if (n > length(styles)) {
        cli::cli_abort(c(
          "There are {length(styles)} square styles, but {n} are needed.",
          i = "Combine categories, or tell some apart by colour and reuse styles with {.fn scale_style_manual}."
        ))
      }
      styles[seq_len(n)]
    },
    guide = guide,
    ...
  )
}

#' @rdname scale_style_discrete
#' @export
scale_style_manual <- function(
  name = ggplot2::waiver(),
  ...,
  values,
  guide = "legend"
) {
  check_styles(values)
  ggplot2::scale_discrete_manual(
    aesthetics = "style",
    name = name,
    values = values,
    guide = guide,
    ...
  )
}

#' @rdname scale_style_discrete
#' @export
scale_style_identity <- function(
  name = ggplot2::waiver(),
  ...,
  guide = "none"
) {
  ggplot2::scale_discrete_identity(
    aesthetics = "style",
    name = name,
    guide = guide,
    ...
  )
}
