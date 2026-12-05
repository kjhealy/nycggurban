style_test_loops <- function(style, side = 1) {
  style_loops(
    x = rep(0, length(style)),
    y = rep(0, length(style)),
    rx = 1,
    ry = 1,
    style = style,
    side = side
  )
}

test_that("style_loops() draws the squares of each style", {
  expect_equal(nrow(style_test_loops("fill")), 4)
  expect_equal(range(style_test_loops("fill")$x), c(-1, 1))
  expect_equal(length(unique(style_test_loops("outline")$loop)), 2)
  expect_equal(length(unique(style_test_loops("frame")$loop)), 2)
  expect_equal(length(unique(style_test_loops("hollow")$loop)), 2)
  expect_equal(length(unique(style_test_loops("quarter")$loop)), 3)
})

test_that("style_loops() gives a frame a heavier line than an outline", {
  inner_half <- function(style) {
    loops <- style_test_loops(style)
    max(loops$x[loops$loop == 2])
  }

  expect_gt(inner_half("outline"), inner_half("frame"))
  expect_lt(inner_half("hollow"), 0.5)
})

test_that("style_loops() puts the quarter in the upper left, inside the line", {
  loops <- style_test_loops("quarter")
  quarter <- loops[loops$loop == 3, ]
  inside <- loops[loops$loop == 2, ]

  expect_equal(range(quarter$x), c(min(inside$x), 0))
  expect_equal(range(quarter$y), c(0, max(inside$y)))
})

test_that("style_loops() scales with the side and follows the cells", {
  loops <- style_test_loops(c("fill", "quarter", "frame"), side = 0.91)

  expect_equal(max(loops$x), 0.91)
  expect_false(is.unsorted(loops$cell))
  expect_equal(as.vector(table(loops$cell)) / 4, c(1, 3, 2))
})

test_that("geom_urban_square() maps categories to styles", {
  cells <- data.frame(x = 1:3, y = 1, use = c("a", "b", "c"))
  default <- ggplot2::ggplot(cells, ggplot2::aes(x, y, style = use)) +
    geom_urban_square()
  manual <- default +
    scale_style_manual(values = c(a = "fill", b = "hollow", c = "quarter"))

  expect_equal(
    ggplot2::layer_data(default)$style,
    c("outline", "frame", "fill")
  )
  expect_equal(
    ggplot2::layer_data(manual)$style,
    c("fill", "hollow", "quarter")
  )
  expect_s3_class(symbol_path(ggplot2::layer_grob(manual)[[1]]), "pathgrob")
  expect_equal(
    ggplot2::get_guide_data(manual, "style")$.label,
    c("a", "b", "c")
  )
})

test_that("geom_urban_square() draws outlines when no style is mapped", {
  cells <- data.frame(x = 1:3, y = 1)
  p <- ggplot2::ggplot(cells, ggplot2::aes(x, y)) + geom_urban_square()

  expect_equal(ggplot2::layer_data(p)$style, rep("outline", 3))
  expect_equal(
    ggplot2::layer_data(p)$colour[[1]],
    urban_inks("brick")[["built"]]
  )
})

test_that("scale_style_identity() uses style names as given", {
  cells <- data.frame(x = 1:2, y = 1, style = c("frame", "fill"))
  p <- ggplot2::ggplot(cells, ggplot2::aes(x, y, style = style)) +
    geom_urban_square() +
    scale_style_identity()

  expect_equal(ggplot2::layer_data(p)$style, c("frame", "fill"))
})

test_that("square styles are checked", {
  cells <- data.frame(x = 1:6, y = 1, use = letters[1:6])
  too_many <- ggplot2::ggplot(cells, ggplot2::aes(x, y, style = use)) +
    geom_urban_square()

  expect_snapshot(error = TRUE, {
    scale_style_manual(values = c(a = "stripes"))
    ggplot2::layer_data(too_many)
    check_styles(c("fill", "dots"))
  })
})

test_that("draw_key_urban_square() draws the style of the key", {
  key <- draw_key_urban_square(
    data.frame(style = "quarter", colour = "green", alpha = NA),
    list(),
    5
  )
  missing <- draw_key_urban_square(
    data.frame(style = NA, colour = "green", alpha = NA),
    list(),
    5
  )

  expect_s3_class(key, "pathgrob")
  expect_s3_class(missing, "null")
})

test_that("geom_urban_square() matches the reference drawing", {
  skip_if_not_installed("vdiffr")
  cells <- data.frame(
    x = 1:5,
    y = 1,
    style = c("outline", "frame", "fill", "hollow", "quarter")
  )
  p <- ggplot2::ggplot(cells, ggplot2::aes(x, y, style = style)) +
    geom_urban_square() +
    scale_style_identity() +
    ggplot2::coord_equal()

  vdiffr::expect_doppelganger("five square styles", p)
})
