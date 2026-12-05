test_that("urban_fonts() returns a family for caps and for text", {
  local_mocked_bindings(available_family = function(family) family)

  expect_equal(
    urban_fonts("manifold"),
    list(caps = "Manifold Extended CF", text = "Manifold CF")
  )
  expect_equal(
    urban_fonts("broadway"),
    list(caps = "Broadway", text = "Subway")
  )
  expect_equal(urban_fonts("narroway")$caps, "Narroway")
  expect_snapshot(urban_fonts("comic"), error = TRUE)
})

test_that("available_family() falls back to the default sans-serif", {
  rlang::reset_warning_verbosity("nycggurban_font_No Such Family 123")

  expect_warning(
    family <- available_family("No Such Family 123"),
    "Can't find the font family"
  )
  expect_equal(family, "")
})
