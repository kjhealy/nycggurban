# geom_urban_rings() checks levels and step definitions

    Code
      ggplot2::layer_grob(p)
    Condition
      Error in `draw_panel()`:
      ! The level aesthetic must be a whole number from 1 to 7.
      x 1 value is outside that range.
      i Add `scale_level_binned()` to class a continuous variable.
    Code
      geom_urban_rings(rings = list(0.3), discs = c(0, 0.5))
    Condition
      Error in `geom_urban_rings()`:
      ! `rings` and `discs` must have one element per level, but have 1 and 2.

