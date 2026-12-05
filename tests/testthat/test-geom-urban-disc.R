lattice <- function() {
  cells <- expand.grid(x = 1:4, y = 1:3)
  cells$level <- rep(c(1, 3, 5), 4)
  cells
}

test_that("disc_loops() draws a ring and a disc, or one solid loop", {
  loops <- disc_loops(
    x = c(0, 10),
    y = c(0, 0),
    rx = 1,
    ry = 1,
    level = c(2, 5),
    steps = c(0.05, 0.31, 0.50, 0.63, 0.93),
    ring = 0.88,
    stroke = 0.09,
    n = 12
  )

  expect_equal(as.vector(table(loops$cell)), c(36, 12))
  radius <- sqrt((loops$x - c(0, 10)[loops$cell])^2 + loops$y^2)
  expect_equal(
    sort(unique(round(radius[loops$cell == 1], 3))),
    c(0.31, 0.835, 0.925)
  )
  expect_equal(unique(round(radius[loops$cell == 2], 3)), 0.93)
})

test_that("disc_loops() keeps each cell's loops contiguous", {
  loops <- disc_loops(
    x = 1:3,
    y = 1:3,
    rx = 0.5,
    ry = 0.5,
    level = c(1, 5, 2),
    steps = c(0.05, 0.31, 0.50, 0.63, 0.93),
    ring = 0.88,
    stroke = 0.09
  )

  expect_false(is.unsorted(loops$cell))
  expect_false(is.unsorted(loops$loop))
})

test_that("lattice_pitch() finds the smallest gap between cell centres", {
  expect_equal(lattice_pitch(c(0, 250, 500, 1000), c(0, 500)), c(250, 500))
  expect_equal(lattice_pitch(c(0, 250, 500), c(7, 7, 7)), c(250, 250))
  expect_equal(lattice_pitch(1, 1), c(1, 1))
})

test_that("geom_urban_disc() scales symbols with the lattice", {
  p <- ggplot2::ggplot(lattice(), ggplot2::aes(x, y, level = level)) +
    geom_urban_disc() +
    ggplot2::coord_equal(xlim = c(0, 5), ylim = c(0, 5), expand = FALSE)
  grob <- ggplot2::layer_grob(p)[[1]]
  expect_s3_class(grob, "urban_symbols")

  path <- symbol_path(grob)
  expect_s3_class(path, "pathgrob")
  first <- as.numeric(path$x)[path$pathId == 1]
  # Half a cell is 0.1 npc wide here, and level 1 has a ring of radius 0.925.
  expect_equal(diff(range(first)), 2 * 0.925 * 0.1, tolerance = 0.01)
})

test_that("geom_urban_disc() drops missing levels silently by default", {
  cells <- lattice()
  cells$level[1:2] <- NA
  p <- ggplot2::ggplot(cells, ggplot2::aes(x, y, level = level)) +
    geom_urban_disc()

  expect_no_warning(grob <- ggplot2::layer_grob(p)[[1]])
  expect_equal(length(unique(symbol_path(grob)$pathId)), 10)
})

test_that("geom_urban_disc() rejects levels it cannot draw", {
  cells <- lattice()
  cells$level[1] <- 9
  p <- ggplot2::ggplot(cells, ggplot2::aes(x, y, level = level)) +
    geom_urban_disc()
  expect_snapshot(ggplot2::layer_grob(p), error = TRUE)

  expect_snapshot(check_levels("a", steps = 1:5), error = TRUE)
})

test_that("geom_urban_disc() maps a factor with the default discrete scale", {
  cells <- lattice()
  cells$level <- factor(
    rep(c("low", "mid", "high"), 4),
    c("low", "mid", "high")
  )
  p <- ggplot2::ggplot(cells, ggplot2::aes(x, y, level = level)) +
    geom_urban_disc()

  expect_equal(ggplot2::layer_data(p)$level, rep(1:3, 4))
})

test_that("draw_key_urban_disc() draws nothing for a missing level", {
  key <- draw_key_urban_disc(
    data.frame(level = NA, colour = "red", alpha = NA),
    list(),
    5
  )
  expect_s3_class(key, "null")

  key <- draw_key_urban_disc(
    data.frame(level = 2, colour = "red", alpha = NA),
    list(),
    5
  )
  expect_s3_class(key, "pathgrob")
})

test_that("geom_urban_disc() matches the reference drawing", {
  skip_if_not_installed("vdiffr")
  cells <- expand.grid(x = 1:8, y = 1:6)
  cells$people <- 4000 * exp(-((cells$x - 3)^2 + (cells$y - 3)^2) / 6)
  p <- ggplot2::ggplot(cells, ggplot2::aes(x, y, level = people)) +
    geom_urban_disc() +
    scale_level_binned(
      name = "Density",
      breaks = c(50, 200, 500, 1200, 3600)
    ) +
    ggplot2::coord_equal()

  vdiffr::expect_doppelganger("disc lattice with binned legend", p)
})

test_that("symbols stay round and fit the cell on a lattice that is not square", {
  cells <- expand.grid(x = c(0, 10, 20), y = c(0, 1))
  cells$level <- 5
  p <- ggplot2::ggplot(cells, ggplot2::aes(x, y, level = level)) +
    geom_urban_disc() +
    ggplot2::coord_cartesian(
      xlim = c(-5, 25),
      ylim = c(-0.5, 1.5),
      expand = FALSE
    )
  path <- symbol_path(ggplot2::layer_grob(p)[[1]], width = 6, height = 2)
  first <- path$pathId == 1

  # Cells are 2 in wide and 1 in tall, so the disc is 0.93 in across.
  width_in <- diff(range(as.numeric(path$x)[first])) * 6
  height_in <- diff(range(as.numeric(path$y)[first])) * 2
  expect_equal(width_in, 0.93, tolerance = 0.01)
  expect_equal(height_in, 0.93, tolerance = 0.01)
})

test_that("geom_urban_disc() counts discrete and binned observations", {
  discrete <- ggplot2::ggplot(ggplot2::mpg, ggplot2::aes(drv, class)) +
    geom_urban_disc(
      ggplot2::aes(level = ggplot2::after_stat(n)),
      stat = "sum"
    ) +
    scale_level_binned(breaks = c(1, 5, 10, 20, 40))
  built <- ggplot2::layer_data(discrete)

  expect_equal(sum(built$n), nrow(ggplot2::mpg))
  expect_true(all(built$level %in% 1:5))
  expect_s3_class(ggplot2::layer_grob(discrete)[[1]], "urban_symbols")

  binned <- ggplot2::ggplot(
    datasets::faithful,
    ggplot2::aes(eruptions, waiting)
  ) +
    geom_urban_disc(
      ggplot2::aes(level = ggplot2::after_stat(count)),
      stat = "bin_2d",
      bins = 10
    ) +
    scale_level_binned(breaks = c(1, 2, 4, 7, 10))
  expect_true(all(ggplot2::layer_data(binned)$level %in% c(1:5, NA)))
})

test_that("position scales leave room for symbols at the edge", {
  cells <- expand.grid(x = 1:4, y = 1:3)
  cells$level <- 3
  p <- ggplot2::ggplot(cells, ggplot2::aes(x, y, level = level)) +
    geom_urban_disc() +
    ggplot2::scale_x_continuous(expand = c(0, 0)) +
    ggplot2::scale_y_continuous(expand = c(0, 0))
  built <- ggplot2::ggplot_build(p)

  expect_equal(built$layout$panel_params[[1]]$x.range, c(0.5, 4.5))
  expect_equal(built$layout$panel_params[[1]]$y.range, c(0.5, 3.5))
})
