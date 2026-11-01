# Automatically add local r_library to R library paths if present
suppressWarnings({
  if (dir.exists("r_library")) {
    local_lib <- normalizePath("r_library", winslash = "/", mustWork = FALSE)
    existing_libs <- .libPaths()
    valid_libs <- existing_libs[dir.exists(existing_libs)]
    .libPaths(unique(c(local_lib, valid_libs)))
  }
})
