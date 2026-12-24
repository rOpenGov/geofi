context("convert_municipality_key_codes")

test_that("two-digit Statistics Finland codes are padded", {
  # Statistics Finland codes wellbeing services counties, employment areas
  # and economic development centres with two digits ("01" to "91").
  k <- convert_municipality_key_codes(geofi::municipality_key_2026)
  akaa <- k[k$kunta == 20, ]
  expect_identical(akaa$hyvinvointialue_code, "08")
  expect_identical(akaa$evk_code, "04")
  expect_identical(akaa$tyollisyysalue_code, "39")
  for (col in c("hyvinvointialue_code", "tyollisyysalue_code", "evk_code",
                "maakunta_code", "vaalipiiri_code")) {
    expect_type(k[[col]], "character")
    expect_true(all(nchar(k[[col]]) == 2), info = col)
  }
  expect_true(all(nchar(k$municipality_code) == 3))
})

test_that("missing codes stay missing", {
  orig <- geofi::municipality_key
  k <- convert_municipality_key_codes(orig)
  for (col in c("sairaanhoitop_code", "ely_code", "vaalipiiri_code",
                "hyvinvointialue_code")) {
    expect_false(any(k[[col]] %in% "NA"), info = col)
    expect_equal(sum(is.na(k[[col]])), sum(is.na(orig[[col]])), info = col)
  }

  k19 <- convert_municipality_key_codes(geofi::municipality_key_2019)
  expect_equal(sum(is.na(k19$hyvinvointialue_code)),
               sum(is.na(geofi::municipality_key_2019$hyvinvointialue_code)))
})
