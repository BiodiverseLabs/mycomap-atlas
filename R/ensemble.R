# One map from several: the ensemble, and where its members disagree.
#
# Atlas fits up to three models per taxon (Maxent, boosted trees, a forest),
# or the small-model ensemble for a sparse taxon. Shown side by side, they
# leave the reader to judge where they agree. The ensemble does that for
# them. Each member that passed its null test is ranked over the ground inside
# its own area of applicability (R/aoa.R), and the ranks are averaged, each
# member weighted by how far its blocked AUC is above chance (AUC - 0.5).
#
# Beside the average is a disagreement layer: the weighted standard deviation
# of the members' ranks at each cell. It is 0 where they agree and reaches 0.5
# where two members put the cell at opposite ends of their ranking.
#
# A cell takes its average only from members whose area of applicability
# holds it. A cell no member knows is outside the ensemble's area as well and
# is hatched. With fewer than ATLAS_ENSEMBLE_MIN_MEMBERS passing members there
# is no ensemble: the one map is the answer.
#
# Ensembles are built after the models, from their stored rasters, and are
# built again whenever a member's raster changes; each member's md5 is kept.
#
# A combined map has a full view too (Steve, 2026-12-10), as a strong map
# does (R/fullextent.R): <slug>.full.png, described by full_map in its JSON,
# built from the members' .full.tif and .full.di.tif when every member keeps
# them. Inside the ground the combined map covers it is that map, cell for
# cell. Beyond it each member places a cell on its own in-area scale, as its
# own full view does (atlas_percentile_in), leaves it out where the cell is
# outside its area of applicability, and the members are weighted as they are
# here. Only the web map's full view reads it: the counts by state, the here
# index, the prior, the sitemap and best-map read the default files.

ATLAS_ENSEMBLE_MIN_MEMBERS <- 2L
# The disagreement map runs from clear (members agree) to this colour at 0.5.
ATLAS_DISAGREEMENT_COLOUR <- c(red = 168, green = 113, blue = 70)

#' Where a taxon's ensemble files live.
atlas_ensemble_path <- function(name, grid = "draft", extension = ".tif") {
  slug <- gsub("(^-|-$)", "", gsub("[^a-z0-9]+", "-", tolower(name)))
  atlas_path("models", grid, "ensemble", paste0(slug, extension))
}

#' A taxon's models that can join its ensemble: strong ones (atlas_map_grade)
#' with a map, with their weights.
atlas_ensemble_members <- function(name, grid = "draft") {
  members <- lapply(names(ATLAS_ALGORITHMS), function(algorithm) {
    metrics <- atlas_read_metrics(name, grid, algorithm)
    raster <- atlas_model_path(name, grid, ".tif", algorithm)
    if (is.null(metrics) || !identical(atlas_metrics_grade(metrics), "strong") || !file.exists(raster)) {
      return(NULL)
    }
    auc <- as.numeric(metrics$auc_mean %||% NA)
    weight <- if (is.finite(auc)) max(0, auc - 0.5) else 0
    if (weight <= 0) return(NULL)
    dissimilarity <- atlas_model_path(name, grid, ".di.tif", algorithm)
    full <- atlas_ensemble_member_full(name, grid, algorithm)
    list(
      algorithm = algorithm, weight = round(weight, 4), auc_mean = auc,
      map_strength = as.numeric(metrics$map_strength %||% atlas_map_strength(metrics$null, metrics$skill)),
      raster = raster, md5 = unname(tools::md5sum(raster)),
      dissimilarity = if (file.exists(dissimilarity)) dissimilarity,
      threshold = as.numeric(metrics$applicability$threshold %||% NA),
      full = full, full_md5 = full$md5
    )
  })
  Filter(Negate(is.null), members)
}

#' A member's full-extent rasters (R/fullextent.R), when it keeps them: a
#' strong map fitted or refreshed since full views were drawn does. NULL
#' otherwise. md5 is the suitability raster's, kept so a full view redrawn
#' on its own (R/fullrefresh.R) builds the combined full view again.
atlas_ensemble_member_full <- function(name, grid, algorithm) {
  paths <- atlas_model_path(name, grid, ATLAS_FULL_EXTS[1:2], algorithm)
  if (!file.exists(paths[[1]])) return(NULL)
  list(raster = paths[[1]], md5 = unname(tools::md5sum(paths[[1]])),
       dissimilarity = if (file.exists(paths[[2]])) paths[[2]])
}

#' Combine members' surfaces into the ensemble's layers.
#'
#' surfaces is a list of single-layer rasters on one grid; dissimilarity a
#' list of their dissimilarity layers (or NULL entries); thresholds and
#' weights one per member. Returns three layers: rank (the weighted mean of
#' the members' ranks), disagreement (the weighted standard deviation, where
#' two or more members know the cell) and known (the share of the members'
#' weight whose area holds the cell).
atlas_ensemble_layers <- function(surfaces, dissimilarity, thresholds, weights) {
  extent <- Reduce(terra::union, lapply(surfaces, terra::ext))
  surfaces <- lapply(surfaces, terra::extend, y = extent)
  ranks <- vapply(seq_along(surfaces), function(i) {
    values <- terra::values(surfaces[[i]], mat = FALSE)
    inside <- is.finite(values)
    layer <- dissimilarity[[i]]
    if (!is.null(layer) && is.finite(thresholds[[i]])) {
      index <- terra::values(terra::extend(layer, extent), mat = FALSE)
      inside <- inside & !(is.finite(index) & index > thresholds[[i]])
    }
    out <- rep(NA_real_, length(values))
    out[inside] <- atlas_rank_scale(values[inside])
    out
  }, numeric(terra::ncell(surfaces[[1]])))
  ranks <- matrix(ranks, ncol = length(surfaces))
  known <- is.finite(ranks)
  w <- matrix(weights, nrow = nrow(ranks), ncol = ncol(ranks), byrow = TRUE) * known
  total <- rowSums(w)
  filled <- ranks
  filled[!known] <- 0
  mean_rank <- ifelse(total > 0, rowSums(w * filled) / total, NA_real_)
  spread <- ifelse(rowSums(known) >= 2L,
                   sqrt(pmax(0, rowSums(w * (filled - mean_rank)^2) / total)), NA_real_)
  any_value <- rowSums(vapply(surfaces, function(r) is.finite(terra::values(r, mat = FALSE)),
                              logical(terra::ncell(surfaces[[1]])))) > 0
  share <- ifelse(any_value, total / sum(weights), NA_real_)
  out <- terra::rast(surfaces[[1]], nlyrs = 3)
  terra::values(out) <- cbind(mean_rank, spread, share)
  names(out) <- c("rank", "disagreement", "known")
  out
}

#' A raster on another's grid: a window of the same grid is extended to it,
#' anything else resampled to it, nearest cell.
atlas_on_grid <- function(raster, template) {
  out <- terra::crop(terra::extend(raster, template), template)
  if (!terra::compareGeom(out, template, stopOnError = FALSE)) {
    out <- terra::resample(raster, template, method = "near")
  }
  out
}

#' The combined map's full view, on the members' full grid: rank and known,
#' as atlas_ensemble_layers makes them.
#'
#' default is the combined map's own layers. Wherever it has a cell (some
#' member's map holds it), the full view is those layers, value for value.
#' Beyond, each member's full raster is placed on that member's in-area scale
#' (its ranks among its own cells inside its area of applicability, as its
#' single full view is: atlas_full_map_layers), cells above the member's
#' threshold on its full index are left to the others, and the members are
#' averaged with the ensemble's weights. A cell some member has a value for
#' but none knows is hatched (rank NA, known 0).
atlas_ensemble_full_layers <- function(default, surfaces, dissimilarity, thresholds, weights,
                                       full, full_dissimilarity) {
  template <- full[[1]]
  n <- terra::ncell(template)
  default <- atlas_on_grid(default, template)
  default_rank <- terra::values(default[["rank"]], mat = FALSE)
  default_known <- terra::values(default[["known"]], mat = FALSE)
  in_area <- is.finite(default_known)
  ranks <- matrix(NA_real_, nrow = n, ncol = length(full))
  any_value <- rep(FALSE, n)
  for (i in seq_along(full)) {
    threshold <- thresholds[[i]]
    own <- terra::values(atlas_on_grid(surfaces[[i]], template), mat = FALSE)
    inside <- is.finite(own)
    if (!is.null(dissimilarity[[i]]) && is.finite(threshold)) {
      index <- terra::values(atlas_on_grid(dissimilarity[[i]], template), mat = FALSE)
      inside <- inside & !(is.finite(index) & index > threshold)
    }
    values <- terra::values(atlas_on_grid(full[[i]], template), mat = FALSE)
    beyond <- !in_area & is.finite(values)
    any_value <- any_value | beyond
    ranked <- beyond
    if (!is.null(full_dissimilarity[[i]]) && is.finite(threshold)) {
      index <- terra::values(atlas_on_grid(full_dissimilarity[[i]], template), mat = FALSE)
      ranked <- ranked & !(is.finite(index) & index > threshold)
    }
    ranks[ranked, i] <- atlas_percentile_in(values[ranked], own[inside])
  }
  known <- is.finite(ranks)
  w <- matrix(weights, nrow = n, ncol = length(full), byrow = TRUE) * known
  total <- rowSums(w)
  filled <- ranks
  filled[!known] <- 0
  beyond_rank <- ifelse(total > 0, rowSums(w * filled) / total, NA_real_)
  beyond_known <- ifelse(any_value, total / sum(weights), NA_real_)
  out <- terra::rast(template, nlyrs = 2)
  terra::values(out) <- cbind(ifelse(in_area, default_rank, beyond_rank),
                              ifelse(in_area, default_known, beyond_known))
  names(out) <- c("rank", "known")
  out
}

#' Draw a combined map's full view and say what it holds: the picture
#' (<slug>.full.png), where it sits, its size and its md5, which the site
#' puts in the picture's URL.
atlas_write_ensemble_full_map <- function(name, grid, members, default) {
  started <- Sys.time()
  layers <- atlas_ensemble_full_layers(
    default,
    lapply(members, function(m) terra::rast(m$raster)),
    lapply(members, function(m) if (!is.null(m$dissimilarity)) terra::rast(m$dissimilarity)),
    vapply(members, function(m) m$threshold, numeric(1)),
    vapply(members, function(m) m$weight, numeric(1)),
    lapply(members, function(m) terra::rast(m$full$raster)),
    lapply(members, function(m) if (!is.null(m$full$dissimilarity)) terra::rast(m$full$dissimilarity))
  )
  rank <- terra::values(layers[["rank"]], mat = FALSE)
  known <- terra::values(layers[["known"]], mat = FALSE)
  # Hatched as the combined map is: ground with a value that no member knows.
  drawable <- terra::rast(layers, nlyrs = 2)
  terra::values(drawable) <- cbind(rank, ifelse(is.finite(known), as.numeric(!is.finite(rank)), NA_real_))
  names(drawable) <- c("rank", "outside")
  in_area <- is.finite(terra::values(atlas_on_grid(default[["known"]], layers), mat = FALSE))
  path <- atlas_ensemble_path(name, grid, ".full.png")
  # Drawn as a single full view is: over the cells with data, at about the
  # grid's 5 km (R/fullextent.R atlas_write_full_map).
  drawn <- atlas_write_map_png(layers[["rank"]], path, layers = terra::trim(drawable),
                               max_pixels = ATLAS_FULL_MAX_PIXELS, trim = TRUE)
  unlink(paste0(drawn$path, ".aux.xml"))
  list(
    map = basename(drawn$path), bounds = drawn$bounds, width = drawn$width, height = drawn$height,
    md5 = unname(tools::md5sum(drawn$path)),
    cells = sum(is.finite(known)),
    beyond_reach = sum(is.finite(known) & !in_area),
    beyond_reach_ranked = sum(is.finite(rank) & !in_area),
    seconds = round(as.numeric(difftime(Sys.time(), started, units = "secs")), 1)
  )
}

#' Draw the disagreement layer: clear where the members agree, brown where
#' they are at opposite ends.
atlas_write_disagreement_png <- function(disagreement, path, max_pixels = 1600) {
  mercator <- atlas_map_warp(disagreement, max_pixels)
  values <- pmin(1, pmax(0, terra::values(mercator)[, 1] / 0.5))
  usable <- is.finite(values)
  colours <- cbind(
    matrix(ATLAS_DISAGREEMENT_COLOUR, nrow = length(values), ncol = 3, byrow = TRUE),
    ifelse(usable, round(220 * values), 0)
  )
  colnames(colours) <- c("red", "green", "blue", "alpha")
  atlas_write_rgba_png(mercator, colours, path)
}

#' Whether a stored ensemble was built from exactly these members.
atlas_ensemble_is_current <- function(metrics, members) {
  if (is.null(metrics) || !length(metrics$members)) return(FALSE)
  grid <- metrics$grid %||% "draft"
  # A member's full raster counts as its map does: a full view drawn since
  # (or none any more) builds the combined one again.
  stored <- vapply(metrics$members, function(m) paste(m$algorithm, m$md5, m$full_md5 %||% ""), character(1))
  now <- vapply(members, function(m) paste(m$algorithm, m$md5, m$full$md5 %||% ""), character(1))
  full_now <- atlas_ensemble_full_wanted(members)
  setequal(stored, now) && file.exists(atlas_ensemble_path(metrics$taxon, grid)) &&
    identical(full_now, !is.null(metrics$full_map)) &&
    (!full_now || file.exists(atlas_ensemble_path(metrics$taxon, grid, ".full.png")))
}

#' Whether a combined map gets a full view: when every member keeps its full
#' rasters. With one missing, the ground beyond would be ranked by the others
#' alone, a different map from the one shown inside.
atlas_ensemble_full_wanted <- function(members) {
  length(members) > 0L && all(vapply(members, function(m) !is.null(m$full), logical(1)))
}

#' Remove a taxon's ensemble files.
atlas_remove_ensemble <- function(name, grid = "draft") {
  paths <- atlas_ensemble_path(name, grid, c(".json", ".tif", ".png", ".disagreement.png", ".full.png",
                                              ".png.aux.xml", ".disagreement.png.aux.xml", ".full.png.aux.xml"))
  existed <- file.exists(paths)
  unlink(paths[existed])
  invisible(any(existed))
}

#' Build, or rebuild, one taxon's ensemble. Returns its metrics, or NULL when
#' the taxon has too few passing members (any old ensemble is removed).
atlas_build_ensemble <- function(name, grid = "draft", force = FALSE) {
  members <- atlas_ensemble_members(name, grid)
  if (length(members) < ATLAS_ENSEMBLE_MIN_MEMBERS) {
    atlas_remove_ensemble(name, grid)
    return(NULL)
  }
  json <- atlas_ensemble_path(name, grid, ".json")
  existing <- if (file.exists(json)) tryCatch(jsonlite::fromJSON(json, simplifyVector = FALSE),
                                              error = function(e) NULL)
  if (!isTRUE(force) && atlas_ensemble_is_current(existing, members)) {
    return(existing)
  }
  layers <- atlas_ensemble_layers(
    lapply(members, function(m) terra::rast(m$raster)),
    lapply(members, function(m) if (!is.null(m$dissimilarity)) terra::rast(m$dissimilarity)),
    vapply(members, function(m) m$threshold, numeric(1)),
    vapply(members, function(m) m$weight, numeric(1))
  )
  raster <- atlas_ensemble_path(name, grid, ".tif")
  dir.create(dirname(raster), recursive = TRUE, showWarnings = FALSE)
  terra::writeRaster(layers, raster, overwrite = TRUE,
                     gdal = c("COMPRESS=DEFLATE", "PREDICTOR=2", "TILED=YES"))
  # Ground no member knows is drawn hatched: its "dissimilarity" is whether
  # any member's area holds it.
  outside <- terra::ifel(is.na(layers[["rank"]]) & !is.na(layers[["known"]]), 1, 0)
  drawn <- atlas_write_map_png(layers[["rank"]], atlas_ensemble_path(name, grid, ".png"),
                               dissimilarity = outside, threshold = 0.5)
  disagreement <- atlas_write_disagreement_png(layers[["disagreement"]],
                                               atlas_ensemble_path(name, grid, ".disagreement.png"))
  # The full view, when every member has one; a failure leaves the combined
  # map as it is, without one, rather than losing it.
  full_png <- atlas_ensemble_path(name, grid, ".full.png")
  full_map <- if (atlas_ensemble_full_wanted(members)) {
    tryCatch(atlas_write_ensemble_full_map(name, grid, members, layers), error = function(e) {
      message("  combined full view failed for ", name, ": ", conditionMessage(e))
      NULL
    })
  }
  if (is.null(full_map)) unlink(c(full_png, paste0(full_png, ".aux.xml")))
  spread <- terra::values(layers[["disagreement"]], mat = FALSE)
  spread <- spread[is.finite(spread)]
  known <- terra::values(layers[["known"]], mat = FALSE)
  known <- known[is.finite(known)]
  weights <- vapply(members, function(m) m$weight, numeric(1))
  metrics <- list(
    taxon = name, grid = grid,
    method = "weighted mean of members' ranks inside their areas of applicability; weight = blocked AUC - 0.5",
    # full_md5 only for a member with a full view.
    members = lapply(members, function(m) {
      Filter(Negate(is.null), m[c("algorithm", "weight", "auc_mean", "map_strength", "md5", "full_md5")])
    }),
    map_strength = round(sum(weights * vapply(members, function(m) m$map_strength, numeric(1))) /
                           sum(weights), 3),
    known_share = if (length(known)) round(mean(known > 0), 4) else NA_real_,
    disagreement_mean = if (length(spread)) round(mean(spread), 4) else NA_real_,
    disagreement_high_share = if (length(spread)) round(mean(spread > 0.25), 4) else NA_real_,
    map = basename(drawn$path), bounds = drawn$bounds, map_scale = drawn$scale,
    disagreement_map = basename(disagreement$path),
    raster = basename(raster),
    built_at = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
  if (!is.null(full_map)) metrics$full_map <- full_map
  atlas_write_json(metrics, json)
  metrics
}

#' Build the ensemble of every taxon with two or more passing members.
atlas_build_ensembles <- function(grid = "draft", force = FALSE, quiet = FALSE) {
  index <- atlas_model_index(grid)
  passed <- index[index$grade %in% "strong" & index$map, , drop = FALSE]
  counts <- table(passed$taxon)
  taxa <- names(counts)[counts >= ATLAS_ENSEMBLE_MIN_MEMBERS]
  # A taxon that has dropped below two passing members loses its ensemble.
  stale <- setdiff(unique(index$taxon), taxa)
  for (name in stale) atlas_remove_ensemble(name, grid)
  built <- 0L
  for (name in taxa) {
    result <- tryCatch(atlas_build_ensemble(name, grid, force = force), error = function(e) {
      message("  ensemble failed for ", name, ": ", conditionMessage(e))
      NULL
    })
    if (!is.null(result)) built <- built + 1L
  }
  if (!isTRUE(quiet)) message(built, " ensembles on the ", grid, " grid")
  invisible(built)
}

#' Why a combined map has no full view yet, worded as the taxon page words it:
#' both read inst/api/full-view-notes.json (web/src/lib/mapView.ts
#' combinedFullViewNote). With every model's full view in place it waits only
#' for the next rebuild of the maps (finishing a release, R/finish.R);
#' otherwise for the next fit of the models named, by their labels.
atlas_combined_full_view_reason <- function(missing = character(0)) {
  notes <- jsonlite::fromJSON(system.file("api", "full-view-notes.json", package = "mycomapatlas"),
                              simplifyVector = TRUE)$combined
  if (!length(missing)) {
    return(notes$every_member)
  }
  models <- if (length(missing) == 1L) {
    missing
  } else {
    paste0(paste(utils::head(missing, -1L), collapse = ", "), notes$and_last, utils::tail(missing, 1L))
  }
  sub("{models}", models, if (length(missing) == 1L) notes$waits_one else notes$waits_many, fixed = TRUE)
}

#' The labels of a combined map's models that have no full view, in the
#' order its JSON lists them: those whose stored metrics name no full_map
#' bounds, as the taxon page judges them (mapView.ts hasFullView).
atlas_ensemble_members_without_full_view <- function(name, grid = "draft") {
  path <- atlas_ensemble_path(name, grid, ".json")
  metrics <- if (file.exists(path)) {
    tryCatch(jsonlite::fromJSON(path, simplifyVector = FALSE), error = function(e) NULL)
  }
  algorithms <- vapply(metrics$members %||% list(), function(m) as.character(m$algorithm %||% NA_character_),
                       character(1))
  algorithms <- algorithms[!is.na(algorithms)]
  missing <- algorithms[vapply(algorithms, function(a) {
    is.null(atlas_read_metrics(name, grid, a)$full_map$bounds)
  }, logical(1))]
  vapply(missing, function(a) ATLAS_ALGORITHMS[[a]]$label %||% a, character(1), USE.NAMES = FALSE)
}
