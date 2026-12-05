.onLoad <- function(libname, pkgname) {
  # Fonts are optional, so a failure to register them must not stop loading.
  try(register_manifold(), silent = TRUE)
}
