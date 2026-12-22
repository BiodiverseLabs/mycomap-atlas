# The map route's two views (R/api.R atlas_map_view_extension): the default
# map within 500 km of the records, and a strong map's full-extent view
# (R/fullextent.R), which the taxon page's toggle asks for with view=full.
# The full view is published only when the box sets ATLAS_FULL_VIEW=on
# (atlas_full_view_on); until then the API neither lists nor serves it. A
# combined map's full view (R/ensemble.R) follows the same switch, on
# ensemble.png?view=full, which mycomap.org's species tab asks for by
# full_map.md5 (speciesAtlas.ts ensembleFullOverlay).

test_that("a view names the file it draws, and anything else is refused", {
  expect_equal(atlas_map_view_extension(NULL), ".png")
  expect_equal(atlas_map_view_extension(""), ".png")
  expect_equal(atlas_map_view_extension("accessible"), ".png")
  expect_equal(atlas_map_view_extension("full"), ".full.png")
  expect_null(atlas_map_view_extension("everywhere"))
})

test_that("the full view is published only when the site says so", {
  with_env(c(ATLAS_FULL_VIEW = ""), expect_false(atlas_full_view_on()))
  with_env(c(ATLAS_FULL_VIEW = "off"), expect_false(atlas_full_view_on()))
  with_env(c(ATLAS_FULL_VIEW = "on"), expect_true(atlas_full_view_on()))
  with_env(c(ATLAS_FULL_VIEW = "TRUE"), expect_true(atlas_full_view_on()))
})

# A strong model with a full view, and a failed one without, as stand-in files:
# the route sends whatever file the view names.
full_view_fixture <- function() {
  for (taxon in c("Strong one", "Failed one")) {
    path <- atlas_model_path(taxon, "draft", ".png", "maxnet")
    dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
    writeLines("the default map", path)
  }
  writeLines("FULL-VIEW-PICTURE", atlas_model_path("Strong one", "draft", ".full.png", "maxnet"))
  atlas_write_json(list(taxon = "Strong one", grade = "strong",
                        full_map = list(map = "strong-one.full.png",
                                        bounds = list(south = 14, west = -170, north = 72, east = -52))),
                   atlas_model_path("Strong one", "draft", ".json", "maxnet"))
}

test_that("with the full view on, the map route serves it and a model names it", {
  with_data_dir({
    full_view_fixture()
    env <- c(ATLAS_DATA_DIR = atlas_data_dir(), ATLAS_FULL_VIEW = "on")
    with_env(env, {
      api <- test_api(env)
      default <- call_api(api, "/api/taxa/Strong%20one/map.png")
      expect_equal(default$status, 200L)
      expect_match(default$body, "the default map", fixed = TRUE)
      expect_match(call_api(api, "/api/taxa/Strong%20one/map.png", query = "view=accessible")$body,
                   "the default map", fixed = TRUE)
      full <- call_api(api, "/api/taxa/Strong%20one/map.png", query = "view=full&v=2026")
      expect_equal(full$status, 200L)
      expect_match(full$body, "FULL-VIEW-PICTURE", fixed = TRUE)
      model <- jsonlite::fromJSON(call_api(api, "/api/taxa/Strong%20one/model")$body)
      expect_equal(model$full_map$bounds$north, 72)
      # A failed map has no full view: it is no better than chance.
      failed <- call_api(api, "/api/taxa/Failed%20one/map.png", query = "view=full")
      expect_equal(failed$status, 404L)
      expect_match(failed$body, "failed maps, and maps fitted before full views, are not drawn beyond their reach", fixed = TRUE)
      expect_equal(call_api(api, "/api/taxa/Strong%20one/map.png", query = "view=sideways")$status, 400L)
    })
  })
})

test_that("with the full view off, as by default, nothing offers or serves it", {
  with_data_dir({
    full_view_fixture()
    env <- c(ATLAS_DATA_DIR = atlas_data_dir(), ATLAS_FULL_VIEW = "")
    with_env(env, {
      api <- test_api(env)
      full <- call_api(api, "/api/taxa/Strong%20one/map.png", query = "view=full")
      expect_equal(full$status, 404L)
      expect_match(full$body, "not published on this site yet", fixed = TRUE)
      expect_false(grepl("FULL-VIEW-PICTURE", full$body, fixed = TRUE))
      # Without full_map the taxon page shows no toggle (web/src/lib/mapView.ts hasFullView).
      model <- jsonlite::fromJSON(call_api(api, "/api/taxa/Strong%20one/model")$body)
      expect_null(model$full_map)
      expect_equal(model$grade, "strong")
      # The default map is untouched.
      expect_match(call_api(api, "/api/taxa/Strong%20one/map.png")$body, "the default map", fixed = TRUE)
    })
  })
})

# A combined map with a full view, and one built before full views, as
# stand-in files.
ensemble_full_fixture <- function() {
  for (taxon in c("Combined one", "Combined old")) {
    for (ext in c(".png", ".disagreement.png")) {
      path <- atlas_ensemble_path(taxon, "draft", ext)
      dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
      writeLines(paste("the combined", ext), path)
    }
    atlas_write_json(c(list(taxon = taxon, members = list(), bounds = list(south = 40, west = -90, north = 50, east = -80)),
                       if (taxon == "Combined one") list(full_map = list(
                         map = "combined-one.full.png", md5 = "0123456789abcdef0123456789abcdef", width = 800, height = 600,
                         bounds = list(south = 14, west = -170, north = 72, east = -52)))),
                     atlas_ensemble_path(taxon, "draft", ".json"))
  }
  writeLines("COMBINED-FULL-VIEW", atlas_ensemble_path("Combined one", "draft", ".full.png"))
  # Two combined maps without a full view: one whose random forest has none
  # (it waits for that model's next fit), one whose models all have theirs
  # (it waits only for the next rebuild of the maps).
  full_bounds <- list(bounds = list(south = 14, west = -170, north = 72, east = -52))
  members <- list(old = c(maxnet = TRUE, rf = FALSE), ready = c(maxnet = TRUE, esm = TRUE))
  for (taxon in c("Combined old", "Combined ready")) {
    have <- members[[if (taxon == "Combined old") "old" else "ready"]]
    for (algorithm in names(have)) {
      path <- atlas_model_path(taxon, "draft", ".json", algorithm)
      dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
      atlas_write_json(c(list(taxon = taxon, algorithm = algorithm), if (have[[algorithm]]) list(full_map = full_bounds)),
                       path)
    }
    if (taxon == "Combined ready") {
      for (ext in c(".png", ".disagreement.png")) writeLines("the combined", atlas_ensemble_path(taxon, "draft", ext))
    }
    atlas_write_json(list(taxon = taxon, members = lapply(names(have), function(a) list(algorithm = a)),
                          bounds = list(south = 40, west = -90, north = 50, east = -80)),
                     atlas_ensemble_path(taxon, "draft", ".json"))
  }
}

# The same sentences as web/src/lib/mapView.test.ts: both come from
# inst/api/full-view-notes.json, so the API and the taxon page cannot drift.
test_that("a combined map's missing full view is explained as the taxon page explains it", {
  expect_equal(atlas_combined_full_view_reason(character(0)),
               "every model in it has its full view, and the combined map's comes with the next rebuild of the maps")
  expect_equal(atlas_combined_full_view_reason("Random forest"),
               "the combined map's full view waits for the next fit of Random forest, which has none yet")
  expect_equal(atlas_combined_full_view_reason(c("Maxent", "Random forest", "Small-model ensemble")),
               paste("the combined map's full view waits for the next fit of Maxent, Random forest and",
                     "Small-model ensemble, which have none yet"))
})

test_that("with the full view on, a combined map names its full view and the ensemble image serves it", {
  with_data_dir({
    ensemble_full_fixture()
    env <- c(ATLAS_DATA_DIR = atlas_data_dir(), ATLAS_FULL_VIEW = "on")
    with_env(env, {
      api <- test_api(env)
      combined <- jsonlite::fromJSON(call_api(api, "/api/taxa/Combined%20one/ensemble")$body)
      expect_equal(combined$full_map$bounds$west, -170)
      expect_equal(combined$full_map$md5, "0123456789abcdef0123456789abcdef")
      expect_equal(combined$full_map$width, 800)
      full <- call_api(api, "/api/taxa/Combined%20one/ensemble.png",
                       query = "view=full&v=0123456789abcdef0123456789abcdef")
      expect_equal(full$status, 200L)
      expect_match(full$body, "COMBINED-FULL-VIEW", fixed = TRUE)
      # The default and the disagreement layer are as they were.
      expect_match(call_api(api, "/api/taxa/Combined%20one/ensemble.png")$body, "the combined .png", fixed = TRUE)
      expect_match(call_api(api, "/api/taxa/Combined%20one/ensemble.png", query = "view=accessible")$body,
                   "the combined .png", fixed = TRUE)
      expect_match(call_api(api, "/api/taxa/Combined%20one/ensemble.png", query = "layer=disagreement")$body,
                   "the combined .disagreement.png", fixed = TRUE)
      # A member without a full view: the 404 names it, as the taxon page does.
      old <- call_api(api, "/api/taxa/Combined%20old/ensemble.png", query = "view=full")
      expect_equal(old$status, 404L)
      expect_equal(jsonlite::fromJSON(old$body)$error,
                   paste("no full view for this combined map yet: the combined map's full view waits for the next",
                         "fit of Random forest, which has none yet"))
      # Every member has its full view: it waits only for the next rebuild.
      ready <- call_api(api, "/api/taxa/Combined%20ready/ensemble.png", query = "view=full")
      expect_equal(ready$status, 404L)
      expect_equal(jsonlite::fromJSON(ready$body)$error,
                   paste("no full view for this combined map yet: every model in it has its full view, and the",
                         "combined map's comes with the next rebuild of the maps"))
      expect_null(jsonlite::fromJSON(call_api(api, "/api/taxa/Combined%20old/ensemble")$body)$full_map)
      # No combined map at all: told so, not that a combined map lacks a full view.
      nobody <- call_api(api, "/api/taxa/Nobody/ensemble.png", query = "view=full")
      expect_equal(nobody$status, 404L)
      expect_match(nobody$body, "no ensemble for this taxon", fixed = TRUE)
      expect_false(grepl("full view", nobody$body, fixed = TRUE))
      # Unknown views, and a full view of the disagreement layer, are refused.
      expect_equal(call_api(api, "/api/taxa/Combined%20one/ensemble.png", query = "view=sideways")$status, 400L)
      expect_equal(call_api(api, "/api/taxa/Combined%20one/ensemble.png", query = "layer=disagreement&view=full")$status,
                   400L)
    })
  })
})

test_that("with the full view off, a combined map neither names nor serves its full view", {
  with_data_dir({
    ensemble_full_fixture()
    env <- c(ATLAS_DATA_DIR = atlas_data_dir(), ATLAS_FULL_VIEW = "")
    with_env(env, {
      api <- test_api(env)
      full <- call_api(api, "/api/taxa/Combined%20one/ensemble.png", query = "view=full")
      expect_equal(full$status, 404L)
      expect_match(full$body, "not published on this site yet", fixed = TRUE)
      expect_false(grepl("COMBINED-FULL-VIEW", full$body, fixed = TRUE))
      combined <- jsonlite::fromJSON(call_api(api, "/api/taxa/Combined%20one/ensemble")$body)
      expect_null(combined$full_map)
      expect_equal(combined$bounds$west, -90)
      expect_match(call_api(api, "/api/taxa/Combined%20one/ensemble.png")$body, "the combined .png", fixed = TRUE)
    })
  })
})

test_that("the status says whether full views are published, so a taxon page knows to offer the toggle", {
  with_data_dir({
    atlas_write_json(list(pulled_at = "2026-12-10T00:00:00Z", records = 10, taxa = 1, fingerprint = "f"),
                     atlas_path("occurrences", "latest.json"))
    for (flag in c("on", "")) {
      env <- c(ATLAS_DATA_DIR = atlas_data_dir(), ATLAS_FULL_VIEW = flag)
      with_env(env, {
        status <- jsonlite::fromJSON(call_api(test_api(env), "/api/status")$body)
        expect_identical(status$fullView, identical(flag, "on"))
      })
    }
  })
})
