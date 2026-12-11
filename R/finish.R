# Finishing a release: what needs every map at once.
#
# A job's workers each fit a share of the models, so nothing they make can
# depend on all of them. Four products do: the "what could grow here" index
# (R/here.R) and the location prior (R/prior.R), both built from every strong
# map; each taxon's combined map of its strong models (R/ensemble.R); and each
# map's counts by state (R/predictions.R), which maps drawn before those
# counts existed lack. Until this step the index was built only by hand, and no
# release made by a job ever carried one, so the Explore page had nothing to
# answer from.
#
# The always-on box keeps no rasters and does no processing, so one more EC2
# worker does it. It pulls the release with its rasters, counts what is
# uncounted, builds the index, uploads what changed and reports it in a shard
# record, as a fitting worker does. Workers may not write releases; the box
# reads the record and writes the finished release. The nightly run finishes
# whatever current release is not marked finished, so a night with nothing to
# fit still finishes a release that never was.

# Raised whenever finishing comes to add something new, so that every
# release is finished again under the new rule. 2: the location prior, the
# index ranked inside each map's area of applicability, and the combined maps
# (until now built only by hand, so no job's release had them). 3: the
# prior's trust signals (models per cell and their spread, map strength per
# taxon, each model's area-of-applicability index and threshold), and the weak
# maps' ranks, filed privately. 4: the continent export (R/continent.R), from
# the strong maps' full-extent files, filed privately. 5: the continent
# export gains the prior's map strength per taxon and models and rank spread
# per cell, an unknown area of applicability where no model has a threshold
# (it read as inside), and a .tsv.gz always beside its parquet (Vision,
# 2026-10-13). 6: every map drawn in whole 50 km blocks (R/blocks.R),
# redrawn, and counted by state again from the drawn cells. 7: each combined
# map gains its full view (<slug>.full.png, R/ensemble.R), built from its
# strong members' full-extent rasters (Steve, 2026-12-10). Finishing again
# refits nothing: it reads the release's maps and adds what it builds.
ATLAS_FINISH_VERSION <- 7L

#' Whether a release has been finished under the current rule.
#' A release finished under a later rule than this code knows counts as
#' finished: an older image never finishes it again.
atlas_release_finished <- function(release) {
  isTRUE(as.integer(release$finished$version %||% 0L) >= ATLAS_FINISH_VERSION)
}

#' The job id a finishing run goes under: its own, so its worker and record
#' never mix with a fitting job's.
atlas_finish_id <- function(release_id) paste0("finish-", release_id)

#' On the worker: finish one release and report what changed.
#'
#' Pulls the release with its rasters, counts every map not yet counted by
#' state, builds the index and the prior, uploads the files that changed and
#' writes the record the box turns into the finished release. count and
#' build_index are replaceable for tests.
atlas_finish_release_work <- function(store = atlas_store(), release, grid = "draft", workers = 1L,
                                      quiet = FALSE, count = atlas_count_regions,
                                      build_index = atlas_build_finish_indexes,
                                      ensembles = atlas_build_ensembles, trim = atlas_block_trim_release,
                                      land = atlas_block_land_file) {
  say <- function(...) if (!isTRUE(quiet)) message(...)
  atlas_refuse_frozen(release)
  started <- Sys.time()
  manifest <- atlas_store_text(store, paste0("releases/", grid, "/", release, ".json"))
  # Every raster but the full views of maps that are not strong, which
  # nothing here reads (atlas_pull_release). A strong map's are read by the
  # continent export and by its combined map's full view.
  atlas_pull_release(store, grid, release = release, rasters = TRUE, quiet = quiet, full_rasters = "strong")

  # Every map drawn in whole blocks of its own area, built again from the
  # pull it was fitted on; a trimmed map's counts by state are cleared, so the
  # count below redoes them from its drawn cells. A map whose area cannot be
  # built again is taken off, with its reason.
  trimmed <- trim(store, land(store, grid, manifest$layers_key), grid = grid, index = manifest$index,
                  workers = workers, quiet = quiet)
  counted <- count(grid = grid, workers = workers, only_missing = TRUE, quiet = quiet)
  # The combined maps: built for each taxon with two or more strong maps,
  # removed for one that has fallen below. The release gets both. Each gets
  # its full view (.full.png) when every member keeps a full raster, and
  # loses an old one when a member no longer does.
  ensemble_dir <- atlas_path("models", grid, "ensemble")
  ensemble_files <- function() {
    files <- list.files(ensemble_dir, pattern = "[.](json|tif|png)$", full.names = TRUE)
    substring(normalizePath(files, winslash = "/"), nchar(normalizePath(atlas_data_dir(), winslash = "/")) + 2L)
  }
  had <- ensemble_files()
  ensembles(grid = grid, quiet = quiet)
  build_index(grid = grid, quiet = quiet)

  # What differs from the release: counted metrics, the combined maps, the
  # new index and prior.
  published <- stats::setNames(vapply(manifest$files, function(f) f$sha256, ""),
                               vapply(manifest$files, function(f) f$path, ""))
  root <- atlas_data_dir()
  metrics <- unlist(lapply(names(ATLAS_ALGORITHMS), function(a) {
    list.files(atlas_model_dir(grid, a), pattern = "[.]json$", full.names = TRUE)
  }), use.names = FALSE)
  # Each map's own files, as trimmed and redrawn (not its full view).
  maps <- atlas_model_map_rasters(grid)
  maps <- c(maps, sub("[.]tif$", ".di.tif", maps), sub("[.]tif$", ".png", maps))
  built <- c(atlas_here_index_path(grid), file.path(atlas_prior_dir(grid), ATLAS_PRIOR_FILES),
             list.files(ensemble_dir, pattern = "[.](json|tif|png)$", full.names = TRUE), maps)
  candidates <- substring(normalizePath(c(metrics, built), winslash = "/", mustWork = FALSE),
                          nchar(normalizePath(root, winslash = "/")) + 2L)
  candidates <- candidates[file.exists(file.path(root, candidates))]
  entries <- atlas_file_entries(candidates)
  changed <- Filter(function(e) !identical(unname(published[e$path]), e$sha256), entries)
  uploaded <- atlas_upload_objects(store, changed)

  id <- atlas_finish_id(release)
  record <- list(
    job = id, shard = 1L, release = release, version = ATLAS_FINISH_VERSION,
    started_at = format(started, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
    finished_at = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
    counted = as.integer(counted %||% 0L),
    trimmed = as.integer(trimmed$trimmed %||% 0L),
    # Maps taken off because their area could not be built again: "not
    # found" (no kept pull holds the record set) and "mismatch" (no pull's
    # area gives the map as stored), each counted and named.
    not_drawn = list(not_found = as.integer(trimmed$not_found %||% 0L),
                     mismatch = as.integer(trimmed$mismatch %||% 0L),
                     none = as.integer(trimmed$none %||% 0L),
                     models = lapply(trimmed$not_drawn %||% list(), function(m) m[c("taxon", "algorithm", "reason")])),
    files = changed,
    removed = as.list(c(setdiff(had, ensemble_files()), atlas_finish_gone_maps(manifest, grid))),
    # Files the box files privately, never in the release: a worker may not
    # write private/ (its IAM policy), so they go up as objects and the box
    # puts them in place (atlas_apply_finish).
    private = c(atlas_upload_private(store, atlas_weak_ranks_path(grid), ATLAS_WEAK_PREFIX),
                atlas_upload_private(store, file.path(atlas_continent_dir(grid), ATLAS_CONTINENT_FILES),
                                     ATLAS_CONTINENT_PREFIX))
  )
  atlas_store_json(store, atlas_shard_key(id, 1L, grid), record)
  say("finished release ", release, ": counted ", record$counted, " maps by state, built the combined maps, index and prior; ",
      length(changed), " files changed, ", uploaded$count, " uploaded (",
      round(uploaded$bytes / 1048576, 1), " MB)")
  invisible(record)
}

#' On the box: turn a finishing worker's record into the finished release.
#'
#' The release is the one the worker started from, with the files it changed
#' put in and everything else, its model index and its pull, kept. Refuses if
#' another release became current in between: finishing that one is the next
#' night's work.
atlas_apply_finish <- function(store = atlas_store(), release, grid = "draft", quiet = FALSE) {
  atlas_refuse_frozen(release)
  id <- atlas_finish_id(release)
  record <- atlas_store_text(store, atlas_shard_key(id, 1L, grid))
  base <- atlas_store_text(store, paste0("releases/", grid, "/", release, ".json"))
  current <- atlas_current_release(store, grid)
  if (!identical(current$id, release)) {
    stop("release ", current$id %||% "(none)", " became current while ", release,
         " was being finished; it is finished next time", call. = FALSE)
  }
  files <- list()
  for (f in base$files) files[[f$path]] <- f
  for (f in record$files) files[[f$path]] <- f
  for (p in unlist(record$removed)) files[[p]] <- NULL

  kept <- base[intersect(names(base), c("job", "job_results", "retired", "partial", "unreported_shards"))]
  index <- atlas_finish_index(base$index, record$not_drawn$models)
  finished <- atlas_write_release(
    store, grid, unname(files), index,
    previous = base$id, note = paste("finished", base$id),
    pull = base$pull, layers_key = base$layers_key, promote = TRUE, quiet = quiet,
    extra = c(kept, list(finished = list(
      version = ATLAS_FINISH_VERSION, from = base$id, counted = record$counted,
      changed = length(record$files), at = record$finished_at,
      not_drawn = record$not_drawn[intersect(names(record$not_drawn), c("not_found", "mismatch", "none"))]
    )))
  )
  # Finishing fits nothing: the finished release was trained on what its base was.
  atlas_trained_ids_quietly(atlas_copy_trained_ids(store, grid, base$id, finished$id), finished$id)
  atlas_place_private(store, record$private, finished$id, grid)
  invisible(finished)
}

ATLAS_WEAK_PREFIX <- "private/atlas-weak"

#' On the worker: upload files bound for a private prefix as objects, and say
#' which: name, hash and size. Missing files are skipped.
atlas_upload_private <- function(store, paths, prefix) {
  paths <- paths[file.exists(paths)]
  if (!length(paths)) return(list())
  root <- normalizePath(atlas_data_dir(), winslash = "/")
  relative <- substring(normalizePath(paths, winslash = "/"), nchar(root) + 2L)
  entries <- atlas_file_entries(relative)
  atlas_upload_objects(store, entries)
  lapply(entries, function(e) list(prefix = prefix, name = basename(e$path), sha256 = e$sha256, bytes = e$bytes))
}

#' On the box: file a finishing worker's private files under the finished
#' release's id.
atlas_place_private <- function(store, entries, release, grid = "draft") {
  for (entry in entries %||% list()) {
    file <- tempfile()
    store$get(atlas_object_key(entry$sha256), file)
    store$put(paste(entry$prefix %||% ATLAS_WEAK_PREFIX, release, grid, entry$name, sep = "/"), file)
    unlink(file)
  }
  invisible(length(entries %||% list()))
}

#' On the box: finish the current release on an EC2 worker, if it needs it.
#'
#' Returns the finished release, or NULL when there was nothing to finish.
#' Launches one worker, launches it again if it is lost without reporting (up
#' to config$max_attempts), and stops it at the deadline.
atlas_finish_on_ec2 <- function(store, grid = "draft", ec2 = NULL, config = atlas_ec2_config(),
                                poll_seconds = 60, wait = Sys.sleep, quiet = FALSE,
                                clock = Sys.time, hours = config$finish_hours %||% 3,
                                image_exists = atlas_image_exists, ...) {
  current <- atlas_current_release(store, grid)
  if (is.null(current) || atlas_release_finished(current)) return(invisible(NULL))
  if (current$id %in% ATLAS_FROZEN_RELEASES) {
    if (!isTRUE(quiet)) message("release ", current$id, " is frozen: it is not finished again")
    return(invisible(NULL))
  }
  atlas_one_worker_on_ec2(
    store, atlas_finish_id(current$id), grid,
    command = sprintf("finish-release --grid=%s --release=%s --workers=$WORKERS", grid, current$id),
    label = paste("release", current$id),
    ec2 = ec2, config = config, poll_seconds = poll_seconds, wait = wait, quiet = quiet,
    clock = clock, hours = hours, image_exists = image_exists
  )
  release <- atlas_apply_finish(store, current$id, grid, quiet = quiet)
  invisible(release)
}

#' On the box: run one command on one EC2 worker until it writes the record
#' at atlas_shard_key(id, 1). Launches the worker, launches it again if it is
#' lost without reporting (up to config$max_attempts), and stops it at the
#' deadline. Finishing a release and building a prior-only job's prior both
#' run this way.
atlas_one_worker_on_ec2 <- function(store, id, grid, command, label, ec2 = NULL, config = atlas_ec2_config(),
                                    poll_seconds = 60, wait = Sys.sleep, quiet = FALSE,
                                    clock = Sys.time, hours = 3, image_exists = atlas_image_exists) {
  say <- function(...) if (!isTRUE(quiet)) message(format(clock(), "%H:%M:%S"), "  ", ...)
  if (identical(image_exists(config$image), FALSE)) {
    stop("the image ", config$image, " is not in its registry, so ", label,
         " could not be finished", call. = FALSE)
  }
  ec2 <- ec2 %||% paws.compute::ec2(config = list(region = config$region))
  deadline <- clock() + hours * 3600
  minutes_left <- function() as.numeric(difftime(deadline, clock(), units = "mins"))
  reported <- function() store$exists(atlas_shard_key(id, 1L, grid))

  terminate_all <- function() {
    running <- atlas_job_instances_unless_down(ec2, id)$instances
    if (is.null(running)) {
      wait(poll_seconds)
      running <- atlas_job_instances(ec2, id)
    }
    running <- running$instance[!running$state %in% ATLAS_EC2_GONE]
    if (length(running)) ec2$terminate_instances(InstanceIds = as.list(running))
  }
  done <- FALSE
  on.exit(if (!done) tryCatch(terminate_all(), error = function(e) NULL), add = TRUE)

  attempts <- 0L
  instance <- NA_character_
  seen <- character()
  unanswered <- 0L
  repeat {
    if (reported()) break
    if (clock() > deadline) {
      stop("finishing ", label, " ran past its ", hours, " h deadline; its worker was stopped",
           call. = FALSE)
    }
    if (!is.na(instance)) {
      # EC2 failing on its own side (a 5xx) is asked again next poll.
      answer <- atlas_job_instances_unless_down(ec2, id)
      if (is.null(answer$instances)) {
        unanswered <- unanswered + 1L
        if (unanswered > ATLAS_EC2_MAX_UNANSWERED) {
          stop("EC2 did not answer for ", unanswered, " polls in a row (", answer$down, "); finishing ", label,
               " stopped", call. = FALSE)
        }
        say("EC2 did not answer (", answer$down, "); asking again at the next poll")
        wait(poll_seconds)
        next
      }
      unanswered <- 0L
      instances <- answer$instances
      seen <- union(seen, instances$instance)
      state <- instances$state[instances$instance == instance]
      gone <- if (length(state)) state[[1]] %in% ATLAS_EC2_GONE else instance %in% seen
      if (gone && !reported()) {
        if (attempts >= config$max_attempts) {
          stop("finishing ", label, " failed ", attempts, " times without reporting",
               call. = FALSE)
        }
        say("finishing worker ", instance, " is gone without reporting; launching another")
        instance <- NA_character_
      }
    }
    if (is.na(instance)) {
      # A finishing worker runs on its own market (ATLAS_EC2_FINISH_MARKET):
      # on demand, a reclaim cannot cost hours of finishing.
      launched <- atlas_launch_worker(ec2, config, id, 1L, grid, attempts + 1L,
                                      minutes = minutes_left(), say = say, command = command,
                                      market = config$finish_market %||% config$market %||% "spot")
      if (!is.null(launched)) {
        attempts <- attempts + 1L
        instance <- launched
        say("finishing ", label, ": launched ", instance)
      }
    }
    wait(poll_seconds)
  }
  done <- TRUE
  terminate_all()
  invisible(TRUE)
}

#' A release's map files that a finish removed on this machine: a map with no
#' whole block inside its area is no longer drawn (R/blocks.R).
atlas_finish_gone_maps <- function(manifest, grid = "draft") {
  paths <- vapply(manifest$files, function(f) f$path, "")
  mine <- paths[grepl(paste0("^models/", grid, "/"), paths) & grepl("[.](tif|png)$", paths) &
                  !grepl("[.]full[.]", paths)]
  mine[!file.exists(file.path(atlas_data_dir(), mine))]
}

#' A release's model index with the maps a finish took off marked so: map
#' false, and no map withheld either. Every other entry is as it was.
atlas_finish_index <- function(index, taken_off) {
  off <- vapply(taken_off %||% list(), function(m) paste(m$taxon, m$algorithm %||% "maxnet", sep = "\x1f"), "")
  lapply(index %||% list(), function(e) {
    if (paste(e$taxon, e$algorithm %||% "maxnet", sep = "\x1f") %in% off) {
      e$map <- FALSE
      e$map_withheld <- NULL
    }
    e
  })
}
