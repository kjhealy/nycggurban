metric_box <- function(xmin, ymin, xmax, ymax, crs = 32618) {
  sf::st_as_sfc(sf::st_bbox(
    c(xmin = xmin, ymin = ymin, xmax = xmax, ymax = ymax),
    crs = crs
  ))
}

square <- function(xmin, ymin, side, ...) {
  sf::st_sf(..., geometry = metric_box(xmin, ymin, xmin + side, ymin + side))
}

test_that("urban_grid() anchors cells at multiples of the pitch", {
  grid <- urban_grid(metric_box(583100, 4506100, 583600, 4506400))

  expect_s3_class(grid, "sf")
  expect_named(grid, c("cell", "x", "y", "geometry"))
  expect_equal(nrow(grid), 3 * 2)
  expect_equal(sort(unique(grid$x)), c(583125, 583375, 583625))
  expect_equal(sort(unique(grid$y)), c(4506125, 4506375))
  expect_equal(attr(grid, "pitch"), 250)
  expect_equal(as.numeric(sf::st_area(grid)), rep(250^2, 6))
})

test_that("urban_grid() centres match the cell polygons", {
  grid <- urban_grid(metric_box(583100, 4506100, 583600, 4506400), pitch = 100)
  centres <- sf::st_coordinates(sf::st_centroid(sf::st_geometry(grid)))

  expect_equal(grid$x, unname(centres[, "X"]))
  expect_equal(grid$y, unname(centres[, "Y"]))
})

test_that("urban_grid() converts the pitch to the units of the CRS", {
  feet <- sf::st_transform(metric_box(583000, 4506000, 584000, 4507000), 2263)
  grid <- urban_grid(feet)

  expect_equal(attr(grid, "pitch"), 250 / (1200 / 3937))
  expect_equal(
    attr(urban_grid(feet, units::set_units(0.25, "mi")), "pitch"),
    1320,
    tolerance = 1e-5
  )
})

test_that("urban_grid() rejects unusable input", {
  longlat <- sf::st_transform(
    metric_box(583000, 4506000, 584000, 4507000),
    4326
  )

  expect_snapshot(error = TRUE, {
    urban_grid(longlat)
    urban_grid(data.frame(x = 1))
    urban_grid(metric_box(0, 0, 1000, 1000), pitch = -5)
  })
})

test_that("urban_aggregate() splits totals by area and conserves them", {
  # A 500 m square straddling four 250 m columns and rows unevenly.
  block <- square(583125, 4506000, 500, people = 100, jobs = 40)
  grid <- urban_grid(metric_box(583000, 4506000, 584000, 4506500))
  cells <- urban_aggregate(block, grid, c("people", "jobs"))

  expect_s3_class(cells, "sf")
  expect_equal(nrow(cells), 6)
  expect_equal(sum(cells$people), 100)
  expect_equal(sum(cells$jobs), 40)
  expect_equal(sort(unique(cells$people)), c(12.5, 25))
  expect_equal(attr(cells, "pitch"), 250)
})

test_that("urban_aggregate() averages intensive variables by area", {
  blocks <- rbind(
    square(583000, 4506000, 125, income = 100),
    sf::st_sf(
      income = 20,
      geometry = metric_box(583125, 4506000, 583250, 4506250)
    )
  )
  grid <- urban_grid(metric_box(583000, 4506000, 583250, 4506250))
  cells <- urban_aggregate(blocks, grid, "income", type = "intensive")

  # One quarter-cell at 100 and one half-cell at 20.
  expect_equal(cells$income, (100 * 1 + 20 * 2) / 3)
})

test_that("urban_aggregate() can assign polygons whole by centroid", {
  blocks <- rbind(
    square(583010, 4506010, 50, people = 10),
    square(583270, 4506100, 100, people = 5),
    square(583260, 4506010, 50, people = 7)
  )
  grid <- urban_grid(metric_box(583000, 4506000, 583500, 4506250))
  cells <- urban_aggregate(blocks, grid, "people", method = "centroid")

  expect_equal(cells$people, c(10, 12))
  expect_equal(cells$x, c(583125, 583375))
})

test_that("urban_aggregate() transforms polygons to the CRS of the grid", {
  block <- square(583000, 4506000, 250, people = 80)
  grid <- urban_grid(sf::st_transform(block, 2263))
  cells <- urban_aggregate(block, grid, "people")

  expect_equal(sum(cells$people), 80)
})

test_that("urban_aggregate() rejects unusable input", {
  block <- square(583000, 4506000, 250, people = 80, name = "a")
  grid <- urban_grid(block)

  expect_snapshot(error = TRUE, {
    urban_aggregate(block, grid, "jobs")
    urban_aggregate(block, grid, "name")
    urban_aggregate(block, block, "people")
    urban_aggregate(sf::st_drop_geometry(block), grid, "people")
  })
})
