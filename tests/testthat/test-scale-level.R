test_that("scale_level_binned() classes values and censors those below", {
  scale <- scale_level_binned(breaks = c(50, 200, 500, 1200, 3600))
  scale$train(c(10, 5000))

  expect_equal(
    scale$map(c(10, 50, 200, 201, 800, 3600, 3601, 5000)),
    c(NA, 1, 1, 2, 3, 4, 5, 5)
  )
})

test_that("scale_level_binned() honours explicit limits", {
  scale <- scale_level_binned(breaks = c(10, 20), limits = c(0, 30))
  scale$train(c(0, 30))

  expect_equal(scale$map(c(5, 15, 25)), c(1, 2, 3))
})

test_that("scale_level_discrete() follows factor order", {
  scale <- scale_level_discrete()
  x <- factor(c("low", "high", "mid"), levels = c("low", "mid", "high"))
  scale$train(x)

  expect_equal(scale$map(x), c(1, 3, 2))
})
