#' Convert regional codes in on-board municipality key data sets into variable length characters
#'
#' Statistics Finland provides numerical codes of regions as two or three digit characters.
#' By default, those are converted to integers by geofi for convenience, but can be converted back
#' using this function.
#'
#' @param muni_key a municipality key from geofi-package
#'
#' @return tibble with codes converted to variable length characters as provided by Statistics Finland
#'
#' @author Markus Kainu <markus.kainu@@kapsi.fi>, Pyry Kantanen
#'
#' @examples
#'  \dontrun{
#'  convert_municipality_key_codes(muni_key = geofi::municipality_key)
#'  }
#'
#' @rdname convert_municipality_key_codes
#' @export
#'
convert_municipality_key_codes <- function(muni_key = geofi::municipality_key) {

  width_3 <- c("municipality_code", "seutukunta_code")
  width_2 <- c("maakunta_code", "ely_code", "sairaanhoitop_code",
               # "tyossakayntial_code",
               "vaalipiiri_code", "hyvinvointialue_code",
               "tyollisyysalue_code", "evk_code")
  integer_columns <- c("kunta", "kuntaryhmitys_code", "kielisuhde_code", "avi_code",
                "suuralue_code"
                # "kela_vakuutuspiiri_code", "kela_asumistukialue_code",
                )

  # Pad codes with leading zeros, keeping missing codes missing instead of
  # turning them into the string "NA"
  pad_code <- function(x, width) {
    out <- formatC(x, flag = "0", width = width)
    out[is.na(x)] <- NA_character_
    out
  }

  for (col in intersect(width_3, names(muni_key))) {
    muni_key[[col]] <- pad_code(muni_key[[col]], width = 3)
  }
  for (col in intersect(width_2, names(muni_key))) {
    muni_key[[col]] <- pad_code(muni_key[[col]], width = 2)
  }
  for (col in intersect(integer_columns, names(muni_key))) {
    muni_key[[col]] <- as.integer(muni_key[[col]])
  }

  return(muni_key)
}
