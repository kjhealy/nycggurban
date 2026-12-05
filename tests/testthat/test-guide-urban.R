test_that("label_urban_range() labels closed and open classes", {
  expect_equal(
    label_urban_range()(c(50, 200, 3600), c(200, 500, Inf)),
    c("50 · 200", "201 · 500", "over 3600")
  )
  expect_equal(
    label_urban_range(prefix = "$")(c(0, 250000), c(250000, Inf)),
    c("$0 · 250,000", "over $250,000")
  )
  expect_equal(
    label_urban_range(sep = " to ", over = "above ")(c(0.5, 1.5), c(1.5, Inf)),
    c("0.5 to 1.5", "above 1.5")
  )
})

test_that("guide_urban() gives one key per class of a binned scale", {
  cells <- expand.grid(x = 1:8, y = 1:6)
  cells$people <- 4000 * exp(-((cells$x - 3)^2 + (cells$y - 3)^2) / 6)
  p <- ggplot2::ggplot(cells, ggplot2::aes(x, y, level = people)) +
    geom_urban_disc() +
    scale_level_binned(breaks = c(50, 200, 500, 1200, 3600))
  key <- ggplot2::get_guide_data(p, "level")

  expect_equal(key$level, 1:5)
  expect_equal(
    key$.label,
    c(
      "50 · 200",
      "201 · 500",
      "501 · 1200",
      "1201 · 3600",
      "over 3600"
    )
  )
})

test_that("guide_urban() leaves out classes above the data", {
  cells <- data.frame(x = 1:3, y = 1, people = c(60, 300, 450))
  p <- ggplot2::ggplot(cells, ggplot2::aes(x, y, level = people)) +
    geom_urban_disc() +
    scale_level_binned(breaks = c(50, 200, 500, 1200, 3600))
  key <- ggplot2::get_guide_data(p, "level")

  expect_equal(key$level, 1:2)
})

test_that("guide_urban() behaves as a legend for discrete scales", {
  cells <- data.frame(
    x = 1:3,
    y = 1,
    class = factor(c("low", "mid", "high"), c("low", "mid", "high"))
  )
  p <- ggplot2::ggplot(cells, ggplot2::aes(x, y, level = class)) +
    geom_urban_disc() +
    scale_level_discrete(guide = guide_urban())
  key <- ggplot2::get_guide_data(p, "level")

  expect_equal(key$level, 1:3)
  expect_equal(key$.label, c("low", "mid", "high"))
})

test_that("guide_urban() can set the ink of its own legend", {
  guide <- guide_urban(ink = "income")
  plain <- guide_urban()
  custom <- guide_urban(ink = "#123456")

  expect_equal(
    guide$params$theme$legend.text$colour,
    urban_inks()[["income"]]
  )
  expect_equal(custom$params$theme$legend.title$colour, "#123456")
  expect_null(plain$params$theme)
})
