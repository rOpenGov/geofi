context("Statistical grid auxiliary data")

test_that("auxiliary data is joined by cell number, not by the layer row id", {
  # In the real layers the running `id` of the grid and of the link table
  # refer to different cells, while `nro` identifies the same cell in both.
  grid <- sf::st_sf(
    id = 1:3,
    nro = c(2431, 2566, 148),
    euref_x = c(60000, 60000, 120000),
    euref_y = c(6690000, 6695000, 6605000),
    geometry = sf::st_sfc(
      sf::st_point(c(60000, 6690000)),
      sf::st_point(c(60000, 6695000)),
      sf::st_point(c(120000, 6605000)),
      crs = 3067
    )
  )
  aux <- data.frame(
    FID = paste0("hila5km_linkki.", 1:3),
    id = 1:3,
    nro = c(148L, 2431L, 2566L),
    grid_inspire = c("5kmN6605E0120", "5kmN6690E0060", "5kmN6695E0060"),
    euref_x = c(120000L, 60000L, 60000L),
    euref_y = c(6605000L, 6690000L, 6695000L),
    kunnro2026 = c(318L, 43L, 43L)
  )

  local_mocked_bindings(
    check_api_access = function(...) TRUE,
    wfs_api = function(...) structure(list(), class = "wfs_api"),
    to_sf = function(...) grid,
    read_grid_auxiliary = function(...) aux,
    .package = "geofi"
  )

  res <- suppressMessages(get_statistical_grid(resolution = 5, auxiliary_data = TRUE))

  expect_equal(nrow(res), 3)
  expect_false(anyNA(res$kunnro2026))
  expect_equal(res$kunnro2026[res$nro == 148], 318L)
  expect_equal(res$grid_inspire[res$nro == 2431], "5kmN6690E0060")
  expect_equal(res$grid_inspire[res$nro == 2566], "5kmN6695E0060")
})

test_that("every statistical grid cell gets its municipality link data", {
  skip_on_cran()
  skip_if_offline("geo.stat.fi")

  g <- suppressWarnings(suppressMessages(
    get_statistical_grid(resolution = 5, auxiliary_data = TRUE)
  ))
  kunnro_cols <- grep("^kunnro", names(g), value = TRUE)

  expect_true(length(kunnro_cols) > 0)
  expect_false(anyNA(sf::st_drop_geometry(g)[, kunnro_cols]))
})
