test_that("base_ink() darkens the ink only above strength 1", {
  expect_equal(base_ink("#C3B0A0", 1), "#C3B0A0")
  expect_equal(base_ink("#C3B0A0", 0.5), "#C3B0A0")

  darker <- grDevices::col2rgb(base_ink("#C3B0A0", 2))
  expect_true(all(darker < grDevices::col2rgb("#C3B0A0")))
  expect_equal(base_ink("#C3B0A0", 10), base_ink("#C3B0A0", 3))
})

test_that("crop_to() crops in the CRS of the layer", {
  line <- sf::st_sf(
    geometry = sf::st_sfc(
      sf::st_linestring(rbind(c(0, 0), c(1000, 0))),
      crs = 32618
    )
  )
  box <- sf::st_bbox(
    c(xmin = 0, ymin = -10, xmax = 400, ymax = 10),
    crs = 32618
  )

  expect_equal(as.numeric(sf::st_length(crop_to(line, box))), 400)
  expect_equal(crop_to(line, NULL), line)

  far <- sf::st_transform(sf::st_as_sfc(box), 4326)
  expect_equal(
    as.numeric(sf::st_length(crop_to(line, far))),
    400,
    tolerance = 0.01
  )
})

test_that("layer_urban_base() checks its arguments", {
  expect_snapshot(error = TRUE, {
    layer_urban_base(strength = 0)
    layer_urban_base(bbox = "manhattan")
  })
})

test_that("layer_urban_base() returns nothing when all features are off", {
  expect_equal(layer_urban_base(shoreline = FALSE, streets = FALSE), list())
})

test_that("layer_urban_base() leaves out tunnels and offshore lines", {
  skip_if_not_installed("nyclion")
  skip_if_not_installed("nycmaps")
  skip_on_ci()

  streets <- base_streets()
  expect_s3_class(streets, "sf")
  expect_type(streets$major, "logical")

  # A box of open water in the Upper Bay, crossed by the Staten Island Ferry.
  bay <- sf::st_bbox(
    c(xmin = 967000, ymin = 176000, xmax = 972000, ymax = 182000),
    crs = 2263
  )
  expect_equal(nrow(crop_to(streets, bay)), 0)

  layers <- layer_urban_base(
    sf::st_bbox(
      c(xmin = 975000, ymin = 185000, xmax = 1000000, ymax = 210000),
      crs = 2263
    )
  )
  expect_length(layers, 3)
})

test_that("build_base_streets() keeps land streets and flags major roads", {
  line <- function(x0, x1) sf::st_linestring(rbind(c(x0, 5000), c(x1, 5000)))
  lion <- sf::st_sf(
    feature_typ = c("0", "0", "0", "2", "0", "6", "0"),
    segment_typ = c("U", "U", "U", "U", "F", "U", "U"),
    rw_type = c(" 1", "2", "4", "1", "1", "1", "1"),
    geometry = sf::st_sfc(
      line(100, 200),
      line(300, 400),
      line(500, 600),
      line(100, 150),
      line(700, 800),
      line(850, 900),
      line(50000, 60000),
      crs = 2263
    )
  )
  boroughs <- sf::st_sf(
    geometry = sf::st_sfc(
      sf::st_polygon(list(rbind(
        c(0, 0),
        c(10000, 0),
        c(10000, 10000),
        c(0, 10000),
        c(0, 0)
      ))),
      crs = 2263
    )
  )
  streets <- build_base_streets(lion, boroughs)

  # Kept: the local street, the highway, and the private street. Dropped: the
  # tunnel, the non-street feature, the faux segment, and the offshore line.
  expect_equal(nrow(streets), 3)
  expect_equal(streets$major, c(FALSE, TRUE, FALSE))
  expect_named(streets, c("major", "geometry"))
})
