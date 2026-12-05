test_that("urban_panel() is a square of cells snapped to the lattice", {
  panel <- urban_panel(583100, 4506060, cells = 80, pitch = 250, crs = 32618)

  expect_s3_class(panel, "bbox")
  expect_equal(unname(panel[["xmin"]]), 583000)
  expect_equal(unname(panel[["ymin"]]), 4506000)
  expect_equal(unname(panel[["xmax"]] - panel[["xmin"]]), 20000)
  expect_equal(unname(panel[["ymax"]] - panel[["ymin"]]), 20000)
  expect_equal(attr(panel, "pitch"), 250)
  expect_equal(sf::st_crs(panel), sf::st_crs(32618))
})

test_that("urban_panel() can be anchored at its centre", {
  panel <- urban_panel(
    590000,
    4510000,
    cells = 40,
    crs = 32618,
    anchor = "centre"
  )

  expect_equal(unname(panel[["xmin"]]), 585000)
  expect_equal(unname(panel[["ymax"]]), 4515000)
})

test_that("urban_panel() works in feet and registers with urban_grid()", {
  panel <- urban_panel(963000, 172000)
  pitch <- attr(panel, "pitch")
  grid <- urban_grid(panel)

  expect_equal(pitch, 250 / (1200 / 3937))
  expect_equal(nrow(grid), 80 * 80)
  expect_equal(min(grid$x), panel[["xmin"]] + pitch / 2)

  east <- urban_panel(panel[["xmax"]], panel[["ymin"]])
  expect_equal(east[["xmin"]], panel[["xmax"]])
})

test_that("urban_panel_size() gives the true-scale size", {
  metric <- urban_panel(583000, 4506000, crs = 32618)
  feet <- urban_panel(963000, 172000)

  expect_equal(
    urban_panel_size(metric, units = "cm"),
    c(width = 20000 / 48000 * 100, height = 20000 / 48000 * 100)
  )
  expect_equal(urban_panel_size(feet), urban_panel_size(metric))
  expect_equal(
    urban_panel_size(metric, scale = 24000, margin = c(1, 2), units = "cm"),
    c(width = 20000 / 24000 * 100 + 1, height = 20000 / 24000 * 100 + 2)
  )
})

test_that("coord_urban() fixes the plot to the panel", {
  panel <- urban_panel(963000, 172000)
  coord <- coord_urban(panel)

  expect_s3_class(coord, "CoordSf")
  expect_s3_class(coord, "CoordUrban")
  expect_equal(coord$limits$x, unname(panel[c("xmin", "xmax")]))
  expect_equal(coord$limits$y, unname(panel[c("ymin", "ymax")]))
  expect_false(coord$expand)
  expect_snapshot(coord_urban(c(1, 2, 3, 4)), error = TRUE)
})

test_that("coord_urban() without a panel is Cartesian", {
  coord <- coord_urban(xlim = c(0, 5))

  expect_s3_class(coord, "CoordUrban")
  expect_s3_class(coord, "CoordCartesian")
  expect_equal(coord$limits$x, c(0, 5))
})
