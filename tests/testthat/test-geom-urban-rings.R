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

test_that("compose_overprints() multiplies a marked layer onto those beneath", {
  mark <- function(overprint) {
    grid::gTree(overprint = overprint, cl = "urban_symbols")
  }
  base <- grid::rectGrob()
  plain <- mark(FALSE)
  over <- mark(TRUE)

  expect_equal(compose_overprints(list(base, plain)), list(base, plain))

  composed <- compose_overprints(list(base, plain, over))
  expect_length(composed, 1)
  expect_s3_class(composed[[1]], "GridGroup")
  expect_equal(composed[[1]]$op, "multiply")
  expect_identical(composed[[1]]$src, over)
  expect_length(composed[[1]]$dst$children, 2)

  # A marked layer with nothing beneath is drawn as it is.
  expect_equal(compose_overprints(list(over, plain)), list(over, plain))
  # Layers above an overprint stay outside the group.
  expect_length(compose_overprints(list(base, over, plain)), 2)
})

test_that("overprinted inks darken where they overlap under coord_urban()", {
  skip_if_not_installed("ragg")
  skip_if_not_installed("png")
  centre_pixel <- function(overprint, coord) {
    cell <- data.frame(x = 1, y = 1)
    p <- ggplot2::ggplot(cell, ggplot2::aes(x, y)) +
      geom_urban_disc(ggplot2::aes(level = 5), colour = "#FF0000") +
      geom_urban_rings(
        ggplot2::aes(level = 7),
        colour = "#0000FF",
        overprint = overprint
      ) +
      coord +
      ggplot2::theme_void()
    file <- withr::local_tempfile(fileext = ".png")
    ragg::agg_png(file, width = 100, height = 100, background = "white")
    print(p)
    grDevices::dev.off()
    round(png::readPNG(file)[50, 50, 1:3], 2)
  }

  # Without overprinting the blue disc hides the red one. With it, pure red
  # multiplied by pure blue is black.
  expect_equal(centre_pixel(FALSE, coord_urban()), c(0, 0, 1))
  expect_equal(centre_pixel(TRUE, coord_urban()), c(0, 0, 0))

  panel <- sf::st_bbox(c(xmin = 0, ymin = 0, xmax = 2, ymax = 2), crs = 32618)
  expect_equal(centre_pixel(TRUE, coord_urban(panel)), c(0, 0, 0))
})

test_that("overprint accepts other blend modes and rejects unknown ones", {
  over <- grid::gTree(overprint = "darken", cl = "urban_symbols")
  composed <- compose_overprints(list(grid::rectGrob(), over))

  expect_equal(composed[[1]]$op, "darken")
  expect_no_error(geom_urban_disc(overprint = "soft.light"))
  expect_snapshot(error = TRUE, {
    geom_urban_rings(overprint = "smudge")
    geom_urban_square(overprint = 2)
  })
})

test_that("overprint warns when the coord cannot compose layers", {
  rlang::reset_warning_verbosity("nycggurban_overprint_coord")
  cells <- data.frame(x = 1:3, y = 1, level = 1:3)
  p <- ggplot2::ggplot(cells, ggplot2::aes(x, y, level = level)) +
    geom_urban_rings(overprint = TRUE)

  expect_warning(ggplot2::layer_grob(p), "has no effect without")
  expect_no_warning(ggplot2::layer_grob(p + coord_urban()))
})

test_that("geom_urban_rings() matches the reference drawing", {
  skip_if_not_installed("vdiffr")
  cells <- data.frame(x = 1:7, y = 1, level = 1:7)
  p <- ggplot2::ggplot(cells, ggplot2::aes(x, y, level = level)) +
    geom_urban_rings() +
    ggplot2::coord_equal()

  vdiffr::expect_doppelganger("seven ring levels", p)
})
