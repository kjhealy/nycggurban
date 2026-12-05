test_that("urban_inks() returns named inks, with brick as the default", {
  withr::local_options(nycggurban.palette = NULL)
  inks <- urban_inks()

  expect_named(
    inks,
    c("density", "income", "built", "open", "base", "paper")
  )
  expect_equal(inks[["density"]], "#B8401F")
  expect_equal(urban_inks("atlas")[["density"]], "#BF2444")
  expect_equal(urban_inks("harvest")[["open"]], "#2A9D8F")
})

test_that("urban_inks() follows the nycggurban.palette option", {
  withr::local_options(nycggurban.palette = "atlas")

  expect_equal(urban_inks(), urban_inks("atlas"))
  expect_equal(urban_inks("brick")[["density"]], "#B8401F")
})

test_that("urban_inks() rejects unknown palettes", {
  expect_snapshot(urban_inks("neon"), error = TRUE)
})

test_that("ink scales use the data inks in role order", {
  scale <- scale_colour_urban(palette = "atlas")
  scale$train(c("a", "b", "c"))
  expect_equal(scale$map(c("a", "b", "c")), c("#BF2444", "#03538D", "#54366A"))

  fill <- scale_fill_urban(palette = "harvest")
  fill$train(c("a", "b"))
  expect_equal(fill$map(c("a", "b")), c("#D55E00", "#12527F"))
  expect_equal(fill$aesthetics, "fill")
})

test_that("ink scales fail when there are more categories than inks", {
  scale <- scale_colour_urban()
  scale$train(letters[1:5])
  expect_snapshot(scale$map(letters[1:5]), error = TRUE)
})
