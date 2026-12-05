# square styles are checked

    Code
      scale_style_manual(values = c(a = "stripes"))
    Condition
      Error in `scale_style_manual()`:
      ! The style aesthetic must be one of "outline", "frame", "fill", "hollow", or "quarter".
      x Can't draw "stripes".
      i Use `scale_style_manual()` to give the style of each category.
    Code
      ggplot2::layer_data(too_many)
    Condition
      Error in `palette()`:
      ! There are 5 square styles, but 6 are needed.
      i Combine categories, or tell some apart by colour and reuse styles with `scale_style_manual()`.
    Code
      check_styles(c("fill", "dots"))
    Condition
      Error:
      ! The style aesthetic must be one of "outline", "frame", "fill", "hollow", or "quarter".
      x Can't draw "dots".
      i Use `scale_style_manual()` to give the style of each category.

