# geom_urban_disc() rejects levels it cannot draw

    Code
      ggplot2::layer_grob(p)
    Condition
      Error in `draw_panel()`:
      ! The level aesthetic must be a whole number from 1 to 5.
      x 1 value is outside that range.
      i Add `scale_level_binned()` to class a continuous variable.

---

    Code
      check_levels("a", steps = 1:5)
    Condition
      Error:
      ! The level aesthetic must be numeric, not a string.
      i Add `scale_level_discrete()` to map a factor to levels.

