# Jobs: plan on one machine, run shards on others, finish into a release.
#
# Every machine here is a separate data directory, and the store is a folder.
# The fit is the stand-in from helper-batch.R, so a whole cycle takes seconds.

test_that("shards share the work evenly and every task goes to exactly one", {
  costs <- c(9, 1, 1, 1, 4, 4, 3, 3, 2, 2)
  shard <- atlas_assign_shards(costs, 3)
  expect_length(shard, length(costs))
  expect_setequal(unique(shard), 1:3)
  load <- tapply(costs, shard, sum)
  expect_lte(max(load) - min(load), max(costs))
  expect_equal(atlas_assign_shards(c(5, 1), 8), c(1L, 2L))
})

test_that("a job runs on separate machines and finishes into a release", {
  skip_if_not_installed("terra")
  store <- fresh_store()
  boss <- machine()
  on_machine(boss, orchestrator_data(synthetic_occurrences(TAXA)))

  job <- on_machine(boss, atlas_plan_job(store, algorithms = c("maxnet", "rf"), shards = 2L, quiet = TRUE))
  # Three taxa clear 20 cells, for two models; "Tiny" is never planned.
  expect_length(job$tasks, 6L)
  expect_false("Tiny" %in% vapply(job$tasks, function(t) t$taxon, ""))
  expect_equal(atlas_job_status(store, job$id)$missing, 1:2)
  expect_error(atlas_finish_job(store, job$id, quiet = TRUE), "not reported")

  for (n in 1:2) on_machine(machine(), atlas_run_shard(store, job$id, n, quiet = TRUE, fit = fake_fit))
  release <- on_machine(boss, atlas_finish_job(store, job$id, quiet = TRUE))

  expect_equal(atlas_current_release(store)$id, release$id)
  expect_length(release$index, 6L)
  expect_true(all(c("models/draft/taxon-a.json", "models/draft/rf/taxon-c.json",
                    "public/cells.tsv.gz", "layers/draft/manifest.json") %in% release_paths(release)))
  expect_true(atlas_job_status(store, job$id)$finished)
  # Anyone can pull it.
  on_machine(machine(), {
    atlas_pull_release(store, quiet = TRUE)
    expect_true(file.exists(atlas_model_path("Taxon B", "draft", ".json", "rf")))
  })
})

test_that("with nothing changed there is nothing to plan", {
  skip_if_not_installed("terra")
  store <- fresh_store()
  boss <- machine()
  on_machine(boss, orchestrator_data(synthetic_occurrences(TAXA)))
  full_cycle(store, boss)
  expect_null(on_machine(boss, atlas_plan_job(store, algorithms = c("maxnet", "rf"), quiet = TRUE)))
})

test_that("new records refit only their taxon, and everything else stays as it was", {
  skip_if_not_installed("terra")
  store <- fresh_store()
  boss <- machine()
  on_machine(boss, orchestrator_data(synthetic_occurrences(TAXA)))
  first <- full_cycle(store, boss)

  on_machine(boss, orchestrator_data(synthetic_occurrences(c(TAXA[-2], "Taxon B" = 31))))
  job <- on_machine(boss, atlas_plan_job(store, algorithms = c("maxnet", "rf"), quiet = TRUE))
  expect_setequal(vapply(job$tasks, function(t) t$taxon, ""), "Taxon B")
  for (n in seq_len(job$shards)) on_machine(machine(), atlas_run_shard(store, job$id, n, quiet = TRUE, fit = fake_fit))
  second <- on_machine(boss, atlas_finish_job(store, job$id, quiet = TRUE))

  expect_equal(second$previous, first$id)
  expect_false(identical(release_hash(first, "models/draft/taxon-b.json"),
                         release_hash(second, "models/draft/taxon-b.json")))
  expect_identical(release_hash(first, "models/draft/rf/taxon-a.json"),
                   release_hash(second, "models/draft/rf/taxon-a.json"))
})

test_that("new layers make every model stale", {
  skip_if_not_installed("terra")
  store <- fresh_store()
  boss <- machine()
  on_machine(boss, orchestrator_data(synthetic_occurrences(TAXA)))
  full_cycle(store, boss)
  on_machine(boss, orchestrator_data(synthetic_occurrences(TAXA), layer_md5 = "m2"))
  job <- on_machine(boss, atlas_plan_job(store, algorithms = c("maxnet", "rf"), quiet = TRUE))
  expect_length(job$tasks, 6L)
})

test_that("a model that fails keeps its previous version, and is planned again", {
  skip_if_not_installed("terra")
  store <- fresh_store()
  boss <- machine()
  on_machine(boss, orchestrator_data(synthetic_occurrences(TAXA)))
  first <- full_cycle(store, boss)

  on_machine(boss, orchestrator_data(synthetic_occurrences(c(TAXA[-2], "Taxon B" = 31))))
  breaks_b <- local({
    f <- function(name, ...) if (name == "Taxon B") stop("worker ran out of memory") else fake_fit(name, ...)
    environment(f) <- globalenv()
    f
  })
  second <- full_cycle(store, boss, fit = breaks_b)
  expect_equal(second$job_results$failed, 2L)
  expect_identical(release_hash(first, "models/draft/taxon-b.json"),
                   release_hash(second, "models/draft/taxon-b.json"))
  # A failure no step named (here, memory) is not recorded: tried again.
  expect_length(atlas_read_failed_refits(store), 0L)
  again <- on_machine(boss, atlas_plan_job(store, algorithms = c("maxnet", "rf"), quiet = TRUE))
  expect_setequal(vapply(again$tasks, function(t) t$taxon, ""), "Taxon B")
})

test_that("a taxon that drops under the line is retired from the release", {
  skip_if_not_installed("terra")
  store <- fresh_store()
  boss <- machine()
  on_machine(boss, orchestrator_data(synthetic_occurrences(TAXA)))
  full_cycle(store, boss)

  on_machine(boss, orchestrator_data(synthetic_occurrences(c(TAXA[-3], "Taxon C" = 12))))
  job <- on_machine(boss, atlas_plan_job(store, algorithms = c("maxnet", "rf"), quiet = TRUE))
  expect_length(job$tasks, 0L)
  expect_length(job$retire, 2L)
  release <- on_machine(boss, atlas_finish_job(store, job$id, quiet = TRUE))
  expect_false(any(grepl("taxon-c", release_paths(release))))
  expect_false(any(vapply(release$index, function(e) e$taxon == "Taxon C", logical(1))))
})

test_that("a taxon with a map that a later pull sets aside as maybe a plant loses its map that night, and an allow-listed one is fitted again", {
  skip_if_not_installed("terra")
  store <- fresh_store()
  boss <- machine()
  on_machine(boss, orchestrator_data(synthetic_occurrences(TAXA)))
  full_cycle(store, boss)

  occurrences <- synthetic_occurrences(TAXA)
  kingdoms <- stats::setNames(ifelse(unique(occurrences$scientific_name) == "Taxon C", "Plantae", "Fungi"),
                              unique(occurrences$scientific_name))
  aside <- atlas_kingdom_left_out(occurrences, kingdoms)
  expect_equal(aside$set_aside$names$name, "Taxon C")
  on_machine(boss, orchestrator_data(aside$kept))
  job <- on_machine(boss, atlas_plan_job(store, algorithms = c("maxnet", "rf"), quiet = TRUE))
  expect_setequal(vapply(job$retire, function(r) r$taxon, ""), "Taxon C")
  release <- on_machine(boss, atlas_finish_job(store, job$id, quiet = TRUE))
  expect_false(any(grepl("taxon-c", release_paths(release))))

  # On the allow list its records come back, and the next plan fits it again.
  on_machine(boss, orchestrator_data(atlas_kingdom_left_out(occurrences, kingdoms, allow = "Taxon C")$kept))
  again <- on_machine(boss, atlas_plan_job(store, algorithms = c("maxnet", "rf"), quiet = TRUE))
  expect_setequal(vapply(again$tasks, function(t) t$taxon, ""), "Taxon C")
})

test_that("a limited job fits only the richest taxa that need it, and leaves the rest for later", {
  skip_if_not_installed("terra")
  store <- fresh_store()
  boss <- machine()
  on_machine(boss, orchestrator_data(synthetic_occurrences(TAXA)))
  trial <- on_machine(boss, atlas_plan_job(store, algorithms = c("maxnet", "rf"), limit = 1, quiet = TRUE))
  # Taxon B has the most cells: both its models, nothing else.
  expect_setequal(vapply(trial$tasks, function(t) t$taxon, ""), "Taxon B")
  expect_length(trial$tasks, 2L)
  expect_equal(trial$deferred, 4L)
  for (n in seq_len(trial$shards)) on_machine(machine(), atlas_run_shard(store, trial$id, n, quiet = TRUE, fit = fake_fit))
  on_machine(boss, atlas_finish_job(store, trial$id, quiet = TRUE))

  rest <- on_machine(boss, atlas_plan_job(store, algorithms = c("maxnet", "rf"), quiet = TRUE))
  expect_setequal(vapply(rest$tasks, function(t) t$taxon, ""), c("Taxon A", "Taxon C"))
  expect_error(on_machine(boss, atlas_plan_job(store, limit = 0, quiet = TRUE)), "positive number")
})

test_that("a limited job still retires taxa that fell under the line, and only those", {
  skip_if_not_installed("terra")
  store <- fresh_store()
  boss <- machine()
  on_machine(boss, orchestrator_data(synthetic_occurrences(TAXA)))
  full_cycle(store, boss)

  # Taxon A gains records (stale); Taxon C falls under the line.
  on_machine(boss, orchestrator_data(synthetic_occurrences(c("Taxon A" = 28, "Taxon B" = 30, "Taxon C" = 12))))
  job <- on_machine(boss, atlas_plan_job(store, algorithms = "maxnet", limit = 1, quiet = TRUE))
  expect_setequal(vapply(job$tasks, function(t) t$taxon, ""), "Taxon A")
  expect_equal(vapply(job$retire, function(r) r$taxon, ""), "Taxon C")
  release <- on_machine(boss, {
    for (n in seq_len(job$shards)) on_machine(machine(), atlas_run_shard(store, job$id, n, quiet = TRUE, fit = fake_fit))
    atlas_finish_job(store, job$id, quiet = TRUE)
  })
  # Taxon B was neither fitted nor retired: it keeps its model.
  expect_true("models/draft/taxon-b.json" %in% release_paths(release))
})

test_that("a job planned from an older release is refused at the finish", {
  skip_if_not_installed("terra")
  store <- fresh_store()
  boss <- machine()
  on_machine(boss, orchestrator_data(synthetic_occurrences(TAXA)))
  job <- on_machine(boss, atlas_plan_job(store, algorithms = "maxnet", quiet = TRUE))
  for (n in seq_len(job$shards)) on_machine(machine(), atlas_run_shard(store, job$id, n, quiet = TRUE, fit = fake_fit))
  # Meanwhile someone published a release.
  on_machine(machine(), {
    dir.create(atlas_model_dir("draft"), recursive = TRUE)
    atlas_write_json(list(taxon = "Elsewhere"), atlas_model_path("Elsewhere", "draft", ".json"))
    atlas_publish_release(store, quiet = TRUE)
  })
  expect_error(on_machine(boss, atlas_finish_job(store, job$id, quiet = TRUE)), "plan again")
})

test_that("a shard that cannot get its inputs reports nothing", {
  skip_if_not_installed("terra")
  store <- fresh_store()
  boss <- machine()
  on_machine(boss, orchestrator_data(synthetic_occurrences(TAXA)))
  job <- on_machine(boss, atlas_plan_job(store, algorithms = "maxnet", shards = 1L, quiet = TRUE))
  lost <- job$inputs[[1]]$sha256
  unlink(file.path(sub("^file://", "", store$uri), "objects", substr(lost, 1, 2), lost))
  expect_error(on_machine(machine(), atlas_run_shard(store, job$id, 1, quiet = TRUE, fit = fake_fit)))
  expect_equal(atlas_job_status(store, job$id)$done, integer())
})

test_that("workers never need the release's model files", {
  skip_if_not_installed("terra")
  store <- fresh_store()
  boss <- machine()
  on_machine(boss, orchestrator_data(synthetic_occurrences(TAXA)))
  job <- on_machine(boss, atlas_plan_job(store, algorithms = "maxnet", shards = 1L, quiet = TRUE))
  paths <- vapply(job$inputs, function(f) f$path, "")
  expect_false(any(grepl("^models/", paths)))
  expect_true(any(grepl("^occurrences/occurrences-", paths)))
  expect_true("layers/draft/fake.tif" %in% paths)
})

test_that("a refusal is recorded, left alone while nothing changes, and retried when records do", {
  skip_if_not_installed("terra")
  store <- fresh_store()
  boss <- machine()
  # The stand-in fit refuses any taxon called "Sparse ...", as a real fit does
  # when cells without predictor data leave too few presences.
  taxa <- c("Taxon A" = 25, "Sparse one" = 24)
  on_machine(boss, orchestrator_data(synthetic_occurrences(taxa)))
  release <- full_cycle(store, boss)
  refusals <- Filter(function(e) isTRUE(e$refused), release$index)
  expect_length(refusals, 2L)
  expect_equal(release$models$maxnet, 1L)
  expect_false(any(grepl("sparse-one", release_paths(release))))

  expect_null(on_machine(boss, atlas_plan_job(store, algorithms = c("maxnet", "rf"), quiet = TRUE)))

  on_machine(boss, orchestrator_data(synthetic_occurrences(c("Taxon A" = 25, "Sparse one" = 26))))
  job <- on_machine(boss, atlas_plan_job(store, algorithms = c("maxnet", "rf"), quiet = TRUE))
  expect_setequal(vapply(job$tasks, function(t) t$taxon, ""), "Sparse one")
})

test_that("a publish records the refusals its machine's batches made", {
  with_data_dir({
    world <- batch_world(c("Rich one" = 40, "Sparse one" = 25))
    run_batch(world)
    index <- atlas_models_index("draft")
    refused <- Filter(function(e) isTRUE(e$refused), index)
    expect_equal(vapply(refused, function(e) e$taxon, ""), "Sparse one")
    expect_false(is.null(refused[[1]]$fingerprint))
    expect_false(is.null(refused[[1]]$settings_key))
  })
})

# A FungalTraits stand-in: a genus table with one row per genus.
write_guilds <- function(lifestyles) {
  path <- atlas_guild_table_path()
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  utils::write.csv(data.frame(GENUS = names(lifestyles), primary_lifestyle = unname(lifestyles)),
                   path, row.names = FALSE)
}

test_that("a new guild table refits Maxent only, and goes to the workers with the job", {
  skip_if_not_installed("terra")
  store <- fresh_store()
  boss <- machine()
  on_machine(boss, orchestrator_data(synthetic_occurrences(TAXA)))
  full_cycle(store, boss)

  on_machine(boss, write_guilds(c(Taxon = "ectomycorrhizal")))
  job <- on_machine(boss, atlas_plan_job(store, algorithms = c("maxnet", "rf"), quiet = TRUE))
  # The trees take every predictor, so the table cannot stale them.
  expect_setequal(vapply(job$tasks, function(t) t$algorithm, ""), "maxnet")
  expect_length(job$tasks, 3L)
  expect_true("reference/fungaltraits-genera.csv" %in% vapply(job$inputs, function(e) e$path, ""))
  for (n in seq_len(job$shards)) {
    on_machine(machine(), atlas_run_shard(store, job$id, n, quiet = TRUE, fit = fake_fit))
  }
  release <- on_machine(boss, atlas_finish_job(store, job$id, quiet = TRUE))
  # The table is a job input, never a file of the release.
  expect_false(any(grepl("fungaltraits", release_paths(release))))
  # The workers fitted with the planner's table, so nothing is stale now.
  expect_null(on_machine(boss, atlas_plan_job(store, algorithms = c("maxnet", "rf"), quiet = TRUE)))
})

test_that("a worker holding a different guild table refuses its shard", {
  skip_if_not_installed("terra")
  store <- fresh_store()
  boss <- machine()
  on_machine(boss, orchestrator_data(synthetic_occurrences(TAXA)))
  job <- on_machine(boss, atlas_plan_job(store, algorithms = "maxnet", shards = 1L, quiet = TRUE))
  worker <- machine()
  on_machine(worker, write_guilds(c(Taxon = "wood_saprotroph")))
  expect_error(on_machine(worker, atlas_run_shard(store, job$id, 1L, quiet = TRUE, fit = fake_fit)),
               "differs from the one job")
  expect_equal(atlas_job_status(store, job$id)$missing, 1L)
})

# ---- a worker lost part way ----------------------------------------------------

lost_job <- function() {
  store <- fresh_store()
  boss <- machine()
  on_machine(boss, orchestrator_data(synthetic_occurrences(MORE_TAXA)))
  job <- on_machine(boss, atlas_plan_job(store, algorithms = "maxnet", shards = 1L, quiet = TRUE))
  list(store = store, boss = boss, job = job)
}

test_that("a shard whose worker is lost resumes from its saved models and fits none of them twice", {
  skip_if_not_installed("terra")
  s <- lost_job()
  expect_length(s$job$tasks, 5L)
  first <- counting_fit()
  run_until_lost(s$store, s$job, 1L, lost_after(2L, first$fit), save_seconds = 0)
  expect_length(first$taxa(), 2L)
  # Saved, but not finished: a progress record is not a shard's record.
  expect_equal(atlas_shard_saved_count(s$store, s$job$id, 1L), 2L)
  status <- expect_no_warning(atlas_job_status(s$store, s$job$id))
  expect_identical(status$done, integer())
  expect_equal(status$missing, 1L)

  second <- counting_fit()
  on_machine(machine(), atlas_run_shard(s$store, s$job$id, 1L, quiet = TRUE, fit = second$fit))
  expect_length(second$taxa(), 3L)
  expect_length(intersect(first$taxa(), second$taxa()), 0L)

  release <- on_machine(s$boss, atlas_finish_job(s$store, s$job$id, quiet = TRUE))
  expect_length(release$index, 5L)
  expect_equal(release$job_results$fitted, 5L)
  # The models the lost worker saved are in the release, from the store.
  for (name in first$taxa()) {
    expect_true(atlas_model_relpaths(name, "draft", "maxnet")[[1]] %in% release_paths(release), info = name)
  }
  on_machine(machine(), {
    atlas_pull_release(s$store, quiet = TRUE)
    expect_true(file.exists(atlas_model_path(first$taxa()[[1]], "draft", ".json", "maxnet")))
  })
})

test_that("each model's result names the machine that fitted it, across a lost worker's attempts", {
  skip_if_not_installed("terra")
  s <- lost_job()
  old <- Sys.getenv("ATLAS_INSTANCE_TYPE", unset = NA)
  on.exit(if (is.na(old)) Sys.unsetenv("ATLAS_INSTANCE_TYPE") else Sys.setenv(ATLAS_INSTANCE_TYPE = old), add = TRUE)
  first <- counting_fit()
  Sys.setenv(ATLAS_INSTANCE_TYPE = "r7a.8xlarge")
  run_until_lost(s$store, s$job, 1L, lost_after(2L, first$fit), save_seconds = 0)
  second <- counting_fit()
  Sys.setenv(ATLAS_INSTANCE_TYPE = "r7i.8xlarge")
  on_machine(machine(), atlas_run_shard(s$store, s$job$id, 1L, quiet = TRUE, fit = second$fit))
  record <- atlas_store_text(s$store, atlas_shard_key(s$job$id, 1L))
  # The shard's record names the last attempt's machine ...
  expect_equal(record$machine$instance_type, "r7i.8xlarge")
  # ... and each model the one that fitted it.
  fitted_on <- stats::setNames(vapply(record$results, function(r) r$machine$instance_type %||% NA_character_, ""),
                               vapply(record$results, function(r) r$taxon, ""))
  expect_setequal(names(fitted_on), c(first$taxa(), second$taxa()))
  expect_true(all(fitted_on[first$taxa()] == "r7a.8xlarge"))
  expect_true(all(fitted_on[second$taxa()] == "r7i.8xlarge"))
})

test_that("a lost worker's models are kept only as far as its last save", {
  skip_if_not_installed("terra")
  s <- lost_job()
  first <- counting_fit()
  # Saving every hour: lost after two fits, it has saved none of them.
  run_until_lost(s$store, s$job, 1L, lost_after(2L, first$fit), save_seconds = 3600)
  expect_equal(atlas_shard_saved_count(s$store, s$job$id, 1L), 0L)
  second <- counting_fit()
  on_machine(machine(), atlas_run_shard(s$store, s$job$id, 1L, quiet = TRUE, fit = second$fit))
  expect_length(second$taxa(), 5L)
})

test_that("a model that failed before its worker was lost is tried again by the next", {
  skip_if_not_installed("terra")
  s <- lost_job()
  first <- counting_fit(local({
    f <- function(name, ...) if (name == "Taxon B") stop("out of memory") else fake_fit(name, ...)
    environment(f) <- globalenv()
    f
  }))
  run_until_lost(s$store, s$job, 1L, lost_after(4L, first$fit), save_seconds = 0)
  expect_true("Taxon B" %in% first$taxa())
  expect_equal(atlas_shard_saved_count(s$store, s$job$id, 1L), 3L)
  second <- counting_fit()
  record <- on_machine(machine(), atlas_run_shard(s$store, s$job$id, 1L, quiet = TRUE, fit = second$fit))
  expect_true("Taxon B" %in% second$taxa())
  expect_equal(record$counts$fitted, 5L)
  expect_length(record$results, 5L)
})

# ---- finishing a job in part -------------------------------------------------

test_that("a job whose shards did not all report is finished in part, with every model they saved", {
  skip_if_not_installed("terra")
  s <- lost_job()
  first <- counting_fit()
  run_until_lost(s$store, s$job, 1L, lost_after(3L, first$fit), save_seconds = 0)
  # Not by accident: finishing an unreported job still has to be asked for.
  expect_error(on_machine(s$boss, atlas_finish_job(s$store, s$job$id, quiet = TRUE)), "not reported")

  release <- on_machine(s$boss, atlas_finish_job(s$store, s$job$id, quiet = TRUE, partial = TRUE))
  expect_equal(atlas_current_release(s$store)$id, release$id)
  expect_setequal(vapply(release$index, function(e) e$taxon, ""), first$taxa())
  expect_equal(release$job_results$fitted, 3L)
  expect_true(isTRUE(release$partial))
  for (name in first$taxa()) {
    expect_true(atlas_model_relpaths(name, "draft", "maxnet")[[1]] %in% release_paths(release), info = name)
  }

  # The next job plans only what was not saved.
  again <- on_machine(s$boss, atlas_plan_job(s$store, algorithms = "maxnet", quiet = TRUE))
  planned <- vapply(again$tasks, function(t) t$taxon, "")
  expect_length(planned, 2L)
  expect_length(intersect(planned, first$taxa()), 0L)
})

test_that("a job whose shards all reported finishes as before, and is not marked partial", {
  skip_if_not_installed("terra")
  s <- lost_job()
  on_machine(machine(), atlas_run_shard(s$store, s$job$id, 1L, quiet = TRUE, fit = fake_fit))
  release <- on_machine(s$boss, atlas_finish_job(s$store, s$job$id, quiet = TRUE, partial = TRUE))
  expect_length(release$index, 5L)
  expect_null(release$partial)
})

# ---- a pilot: what a full job costs ----------------------------------------------

test_that("a sampled job fits taxa spread from richest to sparsest, and knows how big a full job is", {
  skip_if_not_installed("terra")
  store <- fresh_store()
  boss <- machine()
  on_machine(boss, orchestrator_data(synthetic_occurrences(MORE_TAXA)))
  pilot <- on_machine(boss, atlas_plan_job(store, algorithms = "maxnet", sample = 3, quiet = TRUE))
  # Richest first: B 30, E 28, D 26, A 25, C 22. Three spread evenly: the
  # first, the middle and the last, not the three richest.
  expect_setequal(vapply(pilot$tasks, function(t) t$taxon, ""), c("Taxon B", "Taxon D", "Taxon C"))
  expect_equal(pilot$deferred, 2L)
  expect_equal(pilot$sample, 3L)
  expect_error(on_machine(boss, atlas_plan_job(store, sample = 0, quiet = TRUE)), "positive number")
  expect_error(on_machine(boss, atlas_plan_job(store, sample = 2, limit = 2, quiet = TRUE)), "not both")
})

test_that("a shard records how long each fit took, and the timing of a sample stands for the full job", {
  skip_if_not_installed("terra")
  store <- fresh_store()
  boss <- machine()
  on_machine(boss, orchestrator_data(synthetic_occurrences(MORE_TAXA)))
  pilot <- on_machine(boss, atlas_plan_job(store, algorithms = "maxnet", sample = 3, shards = 1L, quiet = TRUE))
  on_machine(machine(), atlas_run_shard(store, pilot$id, 1L, quiet = TRUE, fit = fake_fit))
  record <- atlas_store_text(store, atlas_shard_key(pilot$id, 1L))
  seconds <- vapply(record$results, function(r) as.numeric(r$seconds %||% NA), 0)
  expect_true(all(is.finite(seconds)))
  timing <- atlas_job_timing(store, pilot$id, fits_at_once = 2)
  expect_equal(timing$timed, 3L)
  expect_equal(timing$full_models, 5L)
  expect_equal(timing$full_cpu_hours, round(mean(seconds) * 5 / 3600, 1))
  expect_equal(timing$full_wall_hours, round(mean(seconds) * 5 / 3600 / 2, 1))
  expect_equal(timing$per_algorithm$algorithm, "maxnet")
})

test_that("a job's release carries each model's area-of-applicability layer, and a refit without one drops it", {
  skip_if_not_installed("terra")
  # A fit that writes a dissimilarity layer beside its raster, as a real one does.
  with_aoa <- local({
    f <- function(name, fingerprint, grid = "draft", algorithm = "maxnet", ...) {
      out <- fake_fit(name, fingerprint, grid = grid, algorithm = algorithm, ...)
      writeLines("dissimilarity", atlas_model_path(name, grid, ".di.tif", algorithm))
      out
    }
    environment(f) <- globalenv()
    f
  })
  store <- fresh_store()
  boss <- machine()
  on_machine(boss, orchestrator_data(synthetic_occurrences(TAXA)))
  release <- full_cycle(store, boss, fit = with_aoa)
  expect_true(all(c("models/draft/taxon-a.di.tif", "models/draft/rf/taxon-c.di.tif") %in% release_paths(release)))
  # Pulled, it is where the index, the prior and the combined maps look for it.
  on_machine(machine(), {
    atlas_pull_release(store, quiet = TRUE)
    expect_true(file.exists(atlas_model_path("Taxon B", "draft", ".di.tif", "rf")))
  })
  # A refit that writes none leaves no stale layer behind.
  on_machine(boss, orchestrator_data(synthetic_occurrences(c(TAXA[-1], "Taxon A" = 26))))
  again <- full_cycle(store, boss, fit = fake_fit)
  expect_false("models/draft/taxon-a.di.tif" %in% release_paths(again))
  expect_true("models/draft/taxon-b.di.tif" %in% release_paths(again))
})
