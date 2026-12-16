# A combined map's full view (R/ensemble.R, Steve 2026-12-10): inside the
# ground the combined map covers it is that map, cell for cell; beyond it
# each member is placed on its own in-area scale, as a single full view is
# (R/fullextent.R), and the members are weighted as the combined map weighs
# them. Built only when every member keeps its full rasters.

# Two members on full_fixture's grid (40 x 40, -1e5..1e5): the default maps
# are the middle strip (|x| < 5e4), as atlas_predict_raster leaves them.
# A rises eastward, B westward. A's area of applicability ends at
# |x| / 1e5 = 0.8, B's at 0.6 (cell centres sit at 0.525, 0.575, 0.625, ...).
two_member_fixture <- function() {
  a <- full_fixture(threshold = 0.8)
  b <- full_fixture(threshold = 0.6)
  terra::values(b$full) <- -terra::values(a$full)
  window <- terra::ext(-5e4, 5e4, -1e5, 1e5)
  b$suitability <- terra::crop(b$full, window)
  list(a = a, b = b, x = terra::xFromCell(a$full, seq_len(terra::ncell(a$full))))
}

ensemble_full_of <- function(f, weights = c(0.3, 0.1)) {
  default <- atlas_ensemble_layers(list(f$a$suitability, f$b$suitability),
                                   list(f$a$dissimilarity, f$b$dissimilarity),
                                   c(f$a$threshold, f$b$threshold), weights)
  full <- atlas_ensemble_full_layers(default, list(f$a$suitability, f$b$suitability),
                                     list(f$a$dissimilarity, f$b$dissimilarity),
                                     c(f$a$threshold, f$b$threshold), weights,
                                     list(f$a$full, f$b$full), list(f$a$full_dissimilarity, f$b$full_dissimilarity))
  list(default = default, full = full)
}

test_that("a combined full view is the combined map, cell for cell, inside the ground it covers", {
  skip_if_not_installed("terra")
  f <- two_member_fixture()
  built <- ensemble_full_of(f)
  default <- terra::extend(built$default, built$full)
  inside <- abs(f$x) < 5e4
  for (layer in c("rank", "known")) {
    expect_identical(terra::values(built$full[[layer]], mat = FALSE)[inside],
                     terra::values(default[[layer]], mat = FALSE)[inside])
  }
  expect_gt(sum(is.finite(terra::values(built$full[["rank"]], mat = FALSE)[inside])), 0L)
})

test_that("beyond it each member ranks a cell on its own in-area scale, and the members are weighted as the combined map weighs them", {
  skip_if_not_installed("terra")
  f <- two_member_fixture()
  weights <- c(0.3, 0.1)
  built <- ensemble_full_of(f, weights)
  rank <- terra::values(built$full[["rank"]], mat = FALSE)
  known <- terra::values(built$full[["known"]], mat = FALSE)
  d <- abs(f$x) / 1e5
  # Both members know the ground just past the reach: A puts the east above
  # anything in its area (1) and B below (0), so the east takes A's share of
  # the weight, and the west B's.
  both_east <- f$x > 5e4 & d <= 0.6
  both_west <- f$x < -5e4 & d <= 0.6
  expect_gt(sum(both_east), 0L)
  expect_equal(unique(rank[both_east]), weights[[1]] / sum(weights))
  expect_equal(unique(rank[both_west]), weights[[2]] / sum(weights))
  expect_equal(unique(known[both_east]), 1)
  # Past B's area only A has a say: its own rank, with A's share known.
  a_only_east <- f$x > 5e4 & d > 0.6 & d <= 0.8
  a_only_west <- f$x < -5e4 & d > 0.6 & d <= 0.8
  expect_gt(sum(a_only_east), 0L)
  expect_equal(unique(rank[a_only_east]), 1)
  expect_equal(unique(rank[a_only_west]), 0)
  expect_equal(unique(known[a_only_east]), weights[[1]] / sum(weights))
  # Past both: hatched, no rank, nobody knows it.
  neither <- d > 0.8
  expect_gt(sum(neither), 0L)
  expect_true(all(is.na(rank[neither])))
  expect_equal(unique(known[neither]), 0)
})

test_that("two identical members give the full view a single map of theirs gets", {
  skip_if_not_installed("terra")
  f <- full_fixture()
  default <- atlas_ensemble_layers(list(f$suitability, f$suitability), list(f$dissimilarity, f$dissimilarity),
                                   c(f$threshold, f$threshold), c(0.2, 0.2))
  full <- atlas_ensemble_full_layers(default, list(f$suitability, f$suitability),
                                     list(f$dissimilarity, f$dissimilarity), c(f$threshold, f$threshold),
                                     c(0.2, 0.2), list(f$full, f$full), list(f$full_dissimilarity, f$full_dissimilarity))
  single <- atlas_full_map_layers(f$full, f$full_dissimilarity, f$suitability, f$dissimilarity, f$threshold)
  expect_equal(terra::values(full[["rank"]], mat = FALSE), terra::values(single[["rank"]], mat = FALSE))
  # Hatched where the single map is hatched.
  expect_identical(is.na(terra::values(full[["rank"]], mat = FALSE)),
                   is.na(terra::values(single[["rank"]], mat = FALSE)))
})

# A strong model as a fit leaves it (as test-ensemble.R's fake_model does),
# with full rasters on a grid three times as wide around its default map.
full_fake_model <- function(name, algorithm, rising = 1, auc = 0.75) {
  full <- terra::rast(nrows = 30, ncols = 30, xmin = -5e4, xmax = 1e5, ymin = -5e4, ymax = 1e5, crs = ATLAS_CRS)
  x <- terra::xFromCell(full, seq_len(terra::ncell(full)))
  terra::values(full) <- rising * x
  window <- terra::crop(full, terra::ext(0, 5e4, 0, 5e4))
  raster <- atlas_model_path(name, "draft", ".tif", algorithm)
  dir.create(dirname(raster), recursive = TRUE, showWarnings = FALSE)
  terra::writeRaster(window, raster, overwrite = TRUE)
  atlas_write_json(list(taxon = name, algorithm = algorithm, skill = "passed", auc_mean = auc,
                        raster = basename(raster), map = sub("[.]tif$", ".png", basename(raster)),
                        null = list(observed_auc = auc, auc_mean = 0.5, auc_sd = 0.05,
                                    design = ATLAS_NULL_DESIGN)),
                   atlas_model_path(name, "draft", ".json", algorithm))
  paths <- atlas_model_path(name, "draft", ATLAS_FULL_EXTS, algorithm)
  terra::writeRaster(full, paths[[1]], overwrite = TRUE)
  index <- full
  terra::values(index) <- 0
  terra::writeRaster(index, paths[[2]], overwrite = TRUE)
  invisible(paths)
}

test_that("a combined map gets a full view when every member has one, and its default files are as without", {
  skip_if_not_installed("terra")
  default_files <- c(".json", ".tif", ".png", ".disagreement.png")
  without <- with_data_dir({
    full_fake_model("Eastern fungus", "maxnet", auc = 0.70)
    full_fake_model("Eastern fungus", "rf", rising = -1, auc = 0.80)
    for (a in c("maxnet", "rf")) unlink(atlas_model_path("Eastern fungus", "draft", ATLAS_FULL_EXTS, a))
    built <- atlas_build_ensemble("Eastern fungus")
    expect_null(built$full_map)
    expect_false(file.exists(atlas_ensemble_path("Eastern fungus", "draft", ".full.png")))
    vapply(atlas_ensemble_path("Eastern fungus", "draft", default_files[-1]), atlas_sha256, "", USE.NAMES = FALSE)
  })
  with_data_dir({
    full_fake_model("Eastern fungus", "maxnet", auc = 0.70)
    full_fake_model("Eastern fungus", "rf", rising = -1, auc = 0.80)
    built <- atlas_build_ensemble("Eastern fungus")
    png <- atlas_ensemble_path("Eastern fungus", "draft", ".full.png")
    expect_true(file.exists(png))
    expect_false(file.exists(paste0(png, ".aux.xml")))
    expect_equal(built$full_map$map, "eastern-fungus.full.png")
    expect_equal(built$full_map$md5, unname(tools::md5sum(png)))
    expect_true(all(c("south", "west", "north", "east") %in% names(built$full_map$bounds)))
    expect_gt(built$full_map$width, 0L)
    expect_gt(built$full_map$height, 0L)
    expect_gt(built$full_map$beyond_reach, 0L)
    # Wider than the combined map: it reaches beyond it.
    expect_lt(built$full_map$bounds$west, built$bounds$west)
    # Written to the JSON the API serves.
    stored <- jsonlite::fromJSON(atlas_ensemble_path("Eastern fungus", "draft", ".json"), simplifyVector = FALSE)
    expect_equal(stored$full_map$md5, built$full_map$md5)
    expect_true(all(vapply(stored$members, function(m) nzchar(m$full_md5 %||% ""), TRUE)))
    # The default files are byte for byte what they are without a full view.
    expect_identical(vapply(atlas_ensemble_path("Eastern fungus", "draft", default_files[-1]), atlas_sha256, "",
                            USE.NAMES = FALSE), without)
  })
})

test_that("a combined full view is built again when a member's full view changes, and goes when one member has none", {
  skip_if_not_installed("terra")
  with_data_dir({
    full_fake_model("Eastern fungus", "maxnet", auc = 0.70)
    rf <- full_fake_model("Eastern fungus", "rf", rising = -1, auc = 0.80)
    first <- atlas_build_ensemble("Eastern fungus")
    # Nothing changed: it stands.
    expect_identical(atlas_build_ensemble("Eastern fungus")$built_at, first$built_at)
    # A member's full view redrawn on its own (R/fullrefresh.R): its map is
    # the same, its full raster is not.
    old <- terra::rast(rf[[1]])
    redrawn <- terra::rast(old)
    terra::values(redrawn) <- terra::values(old) * 2
    rm(old)
    terra::writeRaster(redrawn, rf[[1]], overwrite = TRUE)
    Sys.sleep(1.1)
    again <- atlas_build_ensemble("Eastern fungus")
    expect_false(identical(again$built_at, first$built_at))
    expect_false(is.null(again$full_map))
    # One member without a full view: none for the combined map either, and
    # the old picture goes.
    unlink(atlas_model_path("Eastern fungus", "draft", ATLAS_FULL_EXTS, "rf"))
    partial <- atlas_build_ensemble("Eastern fungus")
    expect_null(partial$full_map)
    expect_false(file.exists(atlas_ensemble_path("Eastern fungus", "draft", ".full.png")))
    expect_true(file.exists(atlas_ensemble_path("Eastern fungus", "draft", ".png")))
    # It comes back when the member gets one: an ensemble stored without a
    # full view is not current once every member has one.
    full_fake_model("Eastern fungus", "rf", rising = -1, auc = 0.80)
    expect_false(is.null(atlas_build_ensemble("Eastern fungus")$full_map))
    # Removing the combined map removes its full view.
    atlas_remove_ensemble("Eastern fungus")
    expect_false(file.exists(atlas_ensemble_path("Eastern fungus", "draft", ".full.png")))
  })
})

test_that("a combined map built before full views gains one once its members have them", {
  skip_if_not_installed("terra")
  with_data_dir({
    full_fake_model("Eastern fungus", "maxnet", auc = 0.70)
    full_fake_model("Eastern fungus", "rf", rising = -1, auc = 0.80)
    built <- atlas_build_ensemble("Eastern fungus")
    # As an ensemble written by the code before: no full_md5, no full_map.
    json <- atlas_ensemble_path("Eastern fungus", "draft", ".json")
    old <- jsonlite::fromJSON(json, simplifyVector = FALSE)
    old$full_map <- NULL
    old$members <- lapply(old$members, function(m) m[setdiff(names(m), "full_md5")])
    atlas_write_json(old, json)
    unlink(atlas_ensemble_path("Eastern fungus", "draft", ".full.png"))
    expect_false(atlas_ensemble_is_current(old, atlas_ensemble_members("Eastern fungus")))
    expect_false(is.null(atlas_build_ensemble("Eastern fungus")$full_map))
  })
})

test_that("a full view that fails leaves the combined map whole, without one", {
  skip_if_not_installed("terra")
  testthat::local_mocked_bindings(atlas_write_ensemble_full_map = function(...) stop("out of memory"))
  with_data_dir({
    full_fake_model("Eastern fungus", "maxnet", auc = 0.70)
    full_fake_model("Eastern fungus", "rf", rising = -1, auc = 0.80)
    expect_message(built <- atlas_build_ensemble("Eastern fungus"), "combined full view failed for Eastern fungus")
    expect_null(built$full_map)
    expect_true(file.exists(atlas_ensemble_path("Eastern fungus", "draft", ".png")))
    expect_true(file.exists(atlas_ensemble_path("Eastern fungus", "draft", ".json")))
  })
})

test_that("a release carries a combined map's full view", {
  skip_if_not_installed("terra")
  with_data_dir({
    full_fake_model("Eastern fungus", "maxnet", auc = 0.70)
    full_fake_model("Eastern fungus", "rf", rising = -1, auc = 0.80)
    atlas_build_ensembles(quiet = TRUE)
    expect_true("models/draft/ensemble/eastern-fungus.full.png" %in% atlas_release_files("draft"))
  })
})

test_that("best-map shows a combined map's default picture and bounds, never its full view", {
  skip_if_not_installed("terra")
  with_data_dir({
    for (a in c("maxnet", "rf")) {
      full_fake_model("Eastern fungus", a, rising = if (a == "rf") -1 else 1, auc = if (a == "rf") 0.8 else 0.7)
      # Drawn, with bounds, as a fit leaves a map best-map can show.
      tif <- atlas_model_path("Eastern fungus", "draft", ".tif", a)
      drawn <- atlas_write_map_png(terra::rast(tif), sub("[.]tif$", ".png", tif))
      json <- atlas_model_path("Eastern fungus", "draft", ".json", a)
      metrics <- jsonlite::fromJSON(json, simplifyVector = FALSE)
      metrics$bounds <- drawn$bounds
      metrics$grade <- "strong"
      atlas_write_json(metrics, json)
    }
    built <- atlas_build_ensemble("Eastern fungus")
    expect_false(is.null(built$full_map))
    choice <- atlas_best_choice("Eastern fungus")
    expect_equal(choice$kind, "ensemble")
    expect_equal(choice$png, atlas_ensemble_path("Eastern fungus", "draft", ".png"))
    stored <- jsonlite::fromJSON(atlas_ensemble_path("Eastern fungus", "draft", ".json"), simplifyVector = FALSE)
    expect_equal(choice$bounds, stored$bounds)
    expect_false(isTRUE(all.equal(choice$bounds, stored$full_map$bounds)))
    overlay <- atlas_best_overlay("Eastern fungus", choice, origin = "https://atlas.example.org")
    expect_false(grepl("full", overlay$url, fixed = TRUE))
  })
})
