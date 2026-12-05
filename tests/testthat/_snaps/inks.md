# urban_inks() rejects unknown palettes

    Code
      urban_inks("neon")
    Condition
      Error in `urban_inks()`:
      ! `palette` must be one of "brick", "atlas", or "harvest", not "neon".

# ink scales fail when there are more categories than inks

    Code
      scale$map(letters[1:5])
    Condition
      Error in `palette()`:
      ! An ink palette has 4 data inks, but 5 are needed.
      i Reduce the number of categories, or set colours by hand.

