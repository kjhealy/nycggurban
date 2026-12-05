#' Legend strip of symbols and class ranges
#'
#' `guide_urban()` is the legend of the *Urban Atlas* plates: one key for each
#' class, each followed by the range of the class, in a single row. It is the
#' default guide of [scale_level_binned()]. For other scales it behaves like
#' [ggplot2::guide_legend()].
#'
#' `label_urban_range()` makes the range labels: the bounds of each class
#' separated by a centred dot, and `over 3600` for the highest class.
#'
#' @param title The legend title.
#' @param labels A function of two arguments, the lower and upper bound of
#'   each class, that returns the labels. The upper bound of the highest class
#'   is `Inf`.
#' @param ink The ink of the legend title and labels: a role from
#'   [urban_inks()], such as `"income"`, or any colour. The default, `NULL`,
#'   leaves the colour to the theme. Set it when a plate has two legends in
#'   different inks.
#' @param nrow The number of rows of keys.
#' @param ... Other arguments passed on to [ggplot2::guide_legend()].
#'
#' @return `guide_urban()` returns a ggplot2 guide. `label_urban_range()`
#'   returns a labelling function.
#' @export
#' @examples
#' label_urban_range()(c(50, 200, 3600), c(200, 500, Inf))
#' label_urban_range(prefix = "$")(c(0, 250000), c(250000, Inf))
guide_urban <- function(
  title = ggplot2::waiver(),
  labels = label_urban_range(),
  ink = NULL,
  nrow = 1,
  ...
) {
  legend <- ggplot2::guide_legend(
    title = title,
    nrow = nrow,
    theme = legend_ink_theme(ink),
    ...
  )
  ggplot2::ggproto(
    "GuideUrban",
    legend,
    extract_key = function(scale, aesthetic, ...) {
      if (!inherits(scale, "ScaleBinned")) {
        return(ggplot2::Guide$extract_key(scale, aesthetic, ...))
      }
      bin_key(scale, aesthetic, labels)
    }
  )
}

#' @rdname guide_urban
#' @param sep The separator between the bounds of a class. The default is a
#'   centred dot with a space on each side.
#' @param prefix Text placed before the first number of each label, such as
#'   `"$"`.
#' @param over The wording for the open-ended highest class.
#' @export
label_urban_range <- function(sep = middle_dot, prefix = "", over = "over ") {
  function(lower, upper) {
    whole <- all(c(lower, upper[is.finite(upper)]) %% 1 == 0)
    # Whole-number classes start one above the previous upper bound.
    start <- lower + if (whole) c(0, rep(1, length(lower) - 1)) else 0
    big_mark <- if (max(lower) >= 10000) "," else ""
    number <- function(x) {
      format(x, big.mark = big_mark, scientific = FALSE, trim = TRUE)
    }
    ifelse(
      is.finite(upper),
      paste0(prefix, number(start), sep, number(upper)),
      paste0(over, prefix, number(lower))
    )
  }
}

legend_ink_theme <- function(ink) {
  if (is.null(ink)) {
    return(NULL)
  }
  inks <- urban_inks()
  colour <- if (ink %in% names(inks)) inks[[ink]] else ink
  ggplot2::theme(
    legend.title = ggplot2::element_text(colour = colour),
    legend.text = ggplot2::element_text(colour = colour)
  )
}

# One legend key per bin of a binned scale, labelled with the bin's range.
bin_key <- function(scale, aesthetic, labels) {
  breaks <- scale$get_breaks()
  limits <- scale$get_limits()
  edges <- sort(unique(c(limits, breaks[!is.na(breaks)])))
  edges <- edges[edges >= limits[[1]] & edges <= limits[[2]]]
  if (length(edges) < 2) {
    return(NULL)
  }
  lower <- edges[-length(edges)]
  upper <- edges[-1]
  middle <- (lower + upper) / 2
  upper[length(upper)] <- Inf

  key <- data.frame(scale$map(middle))
  names(key) <- aesthetic
  key$.value <- middle
  key$.label <- labels(lower, upper)
  key
}

# Built from its code point, because R CMD check requires ASCII source files.
middle_dot <- paste0(" ", intToUtf8(183L), " ")
