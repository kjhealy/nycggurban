# layer_urban_base() checks its arguments

    Code
      layer_urban_base(strength = 0)
    Condition
      Error in `layer_urban_base()`:
      ! `strength` must be a single positive number.
    Code
      layer_urban_base(bbox = "manhattan")
    Condition
      Error in `layer_urban_base()`:
      ! `bbox` must be an <sf>, <sfc>, or <bbox> object, not a string.

