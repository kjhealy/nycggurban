# urban_grid() rejects unusable input

    Code
      urban_grid(longlat)
    Condition
      Error in `urban_grid()`:
      ! `x` must have a projected coordinate reference system.
      i Use `sf::st_transform()` first, for example to EPSG:2263 for New York City.
    Code
      urban_grid(data.frame(x = 1))
    Condition
      Error in `urban_grid()`:
      ! `x` must be an <sf>, <sfc>, or <bbox> object, not a data frame.
    Code
      urban_grid(metric_box(0, 0, 1000, 1000), pitch = -5)
    Condition
      Error in `urban_grid()`:
      ! `pitch` must be a single positive number or a <units> object.

# urban_aggregate() rejects unusable input

    Code
      urban_aggregate(block, grid, "jobs")
    Condition
      Error in `urban_aggregate()`:
      ! Can't find column jobs in `x`.
    Code
      urban_aggregate(block, grid, "name")
    Condition
      Error in `urban_aggregate()`:
      ! Column name must be numeric.
    Code
      urban_aggregate(block, block, "people")
    Condition
      Error in `urban_aggregate()`:
      ! `grid` must be a lattice made by `urban_grid()`.
    Code
      urban_aggregate(sf::st_drop_geometry(block), grid, "people")
    Condition
      Error in `urban_aggregate()`:
      ! `x` must be an <sf> object, not a data frame.

