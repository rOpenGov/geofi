context("Municipality population key year")

fake_pop_layer <- function(kunta, vuosi, til_vuosi) {
  sf::st_sf(
    kunta = kunta,
    vuosi = vuosi,
    til_vuosi = til_vuosi,
    vaesto = seq_along(kunta) * 1000,
    geometry = sf::st_sfc(lapply(seq_along(kunta), function(i) sf::st_point(c(i, i))), crs = 3067)
  )
}

test_that("the key of the border year is joined, not the key of the statistics year", {
  # Kuhmoinen (291) moved from Keski-Suomi to Pirkanmaa on 2021-01-01. The
  # layer for year = 2020 is drawn on 2021 borders (vuosi = 2021).
  layer <- fake_pop_layer(kunta = c("291", "090"), vuosi = 2021L, til_vuosi = 2020L)
  local_mocked_bindings(
    check_api_access = function(...) TRUE,
    wfs_api = function(...) structure(list(), class = "wfs_api"),
    to_sf = function(...) layer,
    .package = "geofi"
  )
  res <- suppressMessages(get_municipality_pop(year = 2020))
  k21 <- geofi::municipality_key_2021
  expect_equal(res$maakunta_code[res$kunta == 291], k21$maakunta_code[k21$kunta == 291])
  expect_equal(res$maakunta_code[res$kunta == 90], k21$maakunta_code[k21$kunta == 90])
  expect_equal(unique(res$year), 2021)
})

test_that("documented early years work although no key exists for them", {
  # The 2011 layer is drawn on 2013 borders; the 2012 layer leaves vuosi empty.
  layer_2011 <- fake_pop_layer(kunta = c("005", "091"), vuosi = 2013L, til_vuosi = 2011L)
  layer_2012 <- fake_pop_layer(kunta = c("005", "091"), vuosi = NA_integer_, til_vuosi = 2012L)
  current <- layer_2011
  local_mocked_bindings(
    check_api_access = function(...) TRUE,
    wfs_api = function(...) structure(list(), class = "wfs_api"),
    to_sf = function(...) current,
    .package = "geofi"
  )
  res11 <- suppressMessages(get_municipality_pop(year = 2011))
  expect_false(anyNA(res11$municipality_name_fi))
  expect_equal(unique(res11$year), 2013)

  current <- layer_2012
  res12 <- suppressMessages(get_municipality_pop(year = 2012))
  expect_false(anyNA(res12$municipality_name_fi))
  expect_equal(unique(res12$year), 2013)
})

test_that("get_municipality_pop works for every documented year online", {
  skip_on_cran()
  skip_if_offline("geo.stat.fi")
  for (y in c(2011, 2012)) {
    res <- suppressWarnings(suppressMessages(get_municipality_pop(year = y)))
    expect_true(methods::is(res, "sf"))
    expect_false(anyNA(res$municipality_name_fi))
  }
})
