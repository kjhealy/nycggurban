radii_of <- function(loops) {
  sort(unique(round(sqrt(loops$x^2 + loops$y^2), 4)))
}

ring_test_loops <- function(level) {
  ring_loops(
    x = rep(0, length(level)),
    y = rep(0, length(level)),
    rx = 1,
    ry = 1,
    level = level,
    rings = urban_ring_steps$rings,
    discs = urban_ring_steps$discs,
    ring = 0.88,
    stroke = 0.09,
    inner_stroke = 0.065,
    n = 12
  )
}

test_that("ring_loops() draws two loops per ring and one for the disc", {
  # Level 1: the outer ring and one inner ring.
  expect_equal(
    radii_of(ring_test_loops(1)),
    c(0.26 - 0.0325, 0.26 + 0.0325, 0.835, 0.925)
  )
  # Level 5: the outer ring, three inner rings, and a disc.
  expect_equal(length(unique(ring_test_loops(5)$loop)), 2 + 3 * 2 + 1)
  # Level 7: the outer ring and a disc.
  expect_equal(radii_of(ring_test_loops(7)), c(0.67, 0.835, 0.925))
})

test_that("ring_loops() never lets neighbouring loops cross", {
  for (level in seq_along(urban_ring_steps$discs)) {
    radii <- radii_of(ring_test_loops(level))
    expect_false(is.unsorted(radii, strictly = TRUE))
    expect_lt(max(radii), 1)
  }
})

test_that("ring_loops() keeps loops in step with their cells", {
  loops <- ring_test_loops(c(7, 1, 4))

  expect_false(is.unsorted(loops$cell))
  expect_equal(
    as.vector(table(loops$cell)) / 12,
    c(3, 4, 10)
  )
})

test_that("geom_urban_rings() draws a path and a legend of symbols", {
  cells <- data.frame(x = 1:7, y = 1, income = c(2, 6, 12, 22, 45, 70, 95))
  p <- ggplot2::ggplot(cells, ggplot2::aes(x, y, level = income)) +
    geom_urban_rings() +
    scale_level_binned(breaks = c(1, 5, 10, 20, 40, 60, 90))

  expect_s3_class(symbol_path(ggplot2::layer_grob(p)[[1]]), "pathgrob")
  expect_equal(ggplot2::layer_data(p)$level, 1:7)
  expect_equal(ggplot2::get_guide_data(p, "level")$level, 1:7)
  expect_equal(
    ggplot2::layer_data(p)$colour[[1]],
    urban_inks("brick")[["income"]]
  )
})

test_that("geom_urban_rings() checks levels and step definitions", {
  cells <- data.frame(x = 1:2, y = 1, level = c(1, 8))
  p <- ggplot2::ggplot(cells, ggplot2::aes(x, y, level = level)) +
    geom_urban_rings()

  expect_snapshot(error = TRUE, {
    ggplot2::layer_grob(p)
    geom_urban_rings(rings = list(0.3), discs = c(0, 0.5))
  })
})

test_that("draw_key_urban_rings() draws nothing for a missing level", {
  missing <- data.frame(level = NA, colour = "blue", alpha = NA)
  present <- data.frame(level = 3, colour = "blue", alpha = NA)

  expect_s3_class(draw_key_urban_rings(missing, list(), 5), "null")
  expect_s3_class(draw_key_urban_rings(present, list(), 5), "pathgrob")
})

test_that("overprint wraps the layer in a multiply group", {
  cells <- data.frame(x = 1:3, y = 1, level = 1:3)
  plain <- ggplot2::ggplot(cells, ggplot2::aes(x, y, level = level)) +
    geom_urban_rings()
  over <- ggplot2::ggplot(cells, ggplot2::aes(x, y, level = level)) +
    geom_urban_rings(overprint = TRUE) +
    geom_urban_disc(overprint = TRUE)

  expect_s3_class(ggplot2::layer_grob(plain)[[1]], "urban_symbols")
  rings <- ggplot2::layer_grob(over, 1)[[1]]
  discs <- ggplot2::layer_grob(over, 2)[[1]]
  expect_s3_class(rings, "GridGroup")
  expect_equal(rings$op, "multiply")
  expect_s3_class(discs, "GridGroup")
  expect_s3_class(symbol_path(rings), "pathgrob")
})

test_that("geom_urban_rings() matches the reference drawing", {
  skip_if_not_installed("vdiffr")
  cells <- data.frame(x = 1:7, y = 1, level = 1:7)
  p <- ggplot2::ggplot(cells, ggplot2::aes(x, y, level = level)) +
    geom_urban_rings() +
    ggplot2::coord_equal()

  vdiffr::expect_doppelganger("seven ring levels", p)
})
