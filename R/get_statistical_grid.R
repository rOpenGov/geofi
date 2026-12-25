#' Get Statistical grid data polygons at two different resolution
#'
#' Thin wrapper around Finnish statistical grid data provided by
#' [Statistics Finland](https://stat.fi/en/services/statistical-data-services/geographic-data/population-grid-data-1-km).
#'
#' @param resolution integer 1 (1km x 1km) or 5 (5km x 5km)
#' @param auxiliary_data logical Whether to include auxiliary data containing municipality membership data. Default \code{FALSE}
#'
#' @return sf object
#'
#' @author Markus Kainu <markus.kainu@@kela.fi>, Joona Lehtomäki <joona.lehtomaki@@iki.fi>
#'
#' @export
#'
#' @examples
#'  \dontrun{
#'  f <- get_statistical_grid(resolution = 5, auxiliary_data = FALSE)
#'  plot(f)
#'  }
#'
#' @rdname get_statistical_grid
#' @export

get_statistical_grid <- function(resolution = 5, auxiliary_data = FALSE){

  # Check if you have access to https://geo.stat.fi/geoserver/wfs
  if (!check_api_access()){
    message("You have no access to https://geo.stat.fi/geoserver/wfs.
Please check your connection, firewall settings and/or review your proxy settings")
  } else {

  # Standard and compulsory query parameters
  base_queries <- list("service" = "WFS", "version" = wfs_providers$Tilastokeskus$version)
  layer <-  paste0(wfs_providers$Tilastokeskus$layer_typename$get_statistical_grid, resolution, "km")
  # Note that there should be at least one parameter: request type.
  queries <- append(base_queries, list(request = "getFeature", typename = layer))

  api_obj <- wfs_api(base_url= wfs_providers$Tilastokeskus$URL, queries = queries)

  sf_obj <- to_sf(api_obj)
  # If the data retrieved has no CRS defined, use ETRS89 / TM35FIN
  # (epsg:3067)
  if (is.na(sf::st_crs(sf_obj))) {
    warning("Coercing CRS to epsg:3067 (ETRS89 / TM35FIN)", call. = FALSE)
    sf::st_crs(sf_obj) <- 3067
  }

  if (auxiliary_data){
    aux_data <- read_grid_auxiliary(resolution)
    sf_obj <- join_grid_auxiliary(sf_obj, aux_data)
  }

  message("Data is licensed under: ", wfs_providers$Tilastokeskus$license)

  return(sf_obj)
  }
}

#' Read the municipality link table of the statistical grid
#'
#' @param resolution integer 1 or 5
#' @return data.frame
#' @noRd
read_grid_auxiliary <- function(resolution) {
  utils::read.csv(paste0("https://geo.stat.fi/geoserver/wfs?service=WFS&version=1.0.0&request=GetFeature&typeName=tilastointialueet:hila", resolution, "km_linkki&outputFormat=csv"))
}

#' Join the municipality link table to the statistical grid cells
#'
#' The `id` and `FID` columns of the grid layer and of the link table are
#' running numbers of each layer and do not identify the same cell, so they
#' must not be used as join keys. The cell number `nro` identifies a cell in
#' both layers (and agrees with the `euref_x` and `euref_y` corner
#' coordinates), so the tables are joined by `nro` only.
#'
#' @param grid sf object returned by the grid layer
#' @param aux_data data.frame returned by `read_grid_auxiliary()`
#' @return sf object
#' @noRd
join_grid_auxiliary <- function(grid, aux_data) {
  aux_data <- aux_data[, setdiff(names(aux_data), c("FID", "id", "euref_x", "euref_y")), drop = FALSE]
  dplyr::left_join(grid, aux_data, by = "nro")
}
