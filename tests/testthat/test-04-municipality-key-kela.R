context("Kela service areas in municipality keys")

test_that("Joensuu and Ilomantsi are in the Eastern Kela service area", {
  # Kela lists Joensuu (167) and Ilomantsi (146) under the Eastern customer
  # service unit (code 4), like the rest of North Karelia (maakunta 12).
  k <- geofi::municipality_key_2026
  expect_equal(k$kela_palvelualue_code[k$kunta %in% c(146, 167)], c(4, 4))
  expect_true(all(k$kela_palvelualue_code[k$maakunta_code == 12] == 4))

  kk <- geofi::municipality_key
  kk <- kk[kk$year == 2026, ]
  expect_equal(kk$kela_palvelualue_code[kk$kunta %in% c(146, 167)], c(4, 4))
  expect_true(all(kk$kela_palvelualue_code[kk$maakunta_code == 12] == 4))

  # The labels must agree with the code
  east_label <- unique(k$kela_palvelualue_name_en[k$kela_palvelualue_code == 4])
  expect_length(east_label, 1)
  expect_equal(unique(k$kela_palvelualue_name_en[k$kunta %in% c(146, 167)]), east_label)
})
