local_fonts <- function(env = parent.frame()) {
  local_mocked_bindings(
    urban_fonts = function(fonts) list(caps = "", text = ""),
    .env = env
  )
}

test_that("theme_urban() sets paper, neatline, and a legend strip", {
  local_fonts()
  theme <- theme_urban(palette = "atlas", ink = "income")

  expect_s3_class(theme, "theme")
  expect_equal(theme$plot.background$fill, "#FDF5EF")
  expect_equal(theme$panel.border$colour, "#C3B0A0")
  expect_equal(theme$legend.position, "top")
  expect_equal(theme$legend.text$colour, "#03538D")
  expect_equal(theme$legend.title$face, "bold")
  expect_equal(theme$plot.caption$colour, "#C3B0A0")
})

test_that("theme_urban() accepts any colour as the legend ink", {
  local_fonts()

  expect_equal(theme_urban(ink = "#123456")$legend.text$colour, "#123456")
  expect_equal(theme_urban()$legend.text$colour, urban_inks()[["density"]])
})

test_that("theme_urban() lets families be overridden", {
  local_fonts()
  theme <- theme_urban(caps_family = "Caps", text_family = "Body")

  expect_equal(theme$legend.title$family, "Caps")
  expect_equal(theme$text$family, "Body")
})

test_that("theme_urban() plate matches the reference drawing", {
  skip_if_not_installed("vdiffr")
  local_fonts()
  cells <- expand.grid(x = 1:8, y = 1:6)
  cells$people <- 4000 * exp(-((cells$x - 3)^2 + (cells$y - 3)^2) / 6)
  p <- ggplot2::ggplot(cells, ggplot2::aes(x, y, level = people)) +
    geom_urban_disc() +
    scale_level_binned(
      name = "DENSITY",
      breaks = c(50, 200, 500, 1200, 3600)
    ) +
    ggplot2::coord_equal() +
    ggplot2::labs(caption = "TEST PLATE") +
    theme_urban()

  vdiffr::expect_doppelganger("plate with legend strip", p)
})

test_that("theme_urban() can draw axes for charts", {
  local_fonts()
  plate <- theme_urban()
  chart <- theme_urban(axes = TRUE)

  expect_s3_class(plate$axis.text, "ggplot2::element_blank")
  expect_equal(chart$axis.text$colour, "#C3B0A0")
  expect_equal(chart$axis.title.y$angle, 90)
  expect_equal(chart$axis.title$face, "bold")
})
